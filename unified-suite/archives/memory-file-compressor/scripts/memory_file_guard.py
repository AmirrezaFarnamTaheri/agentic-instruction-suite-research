#!/usr/bin/env python3
"""Deterministic guard for safe memory-file compression.

The script does not call an LLM. It inspects files, validates a compressed
candidate against protected-content invariants, and applies a validated
candidate with a verified backup plus atomic replacement.
"""

from __future__ import annotations

import argparse
import hashlib
import json
import os
import re
import shutil
import sys
import tempfile
from collections import Counter
from dataclasses import dataclass, field
from pathlib import Path
from typing import Iterable


COMPRESSIBLE_EXTENSIONS = {".md", ".markdown", ".txt", ".rst", ".typ", ".typst", ".tex"}
CONFIG_EXTENSIONS = {".json", ".yaml", ".yml", ".toml", ".ini", ".cfg", ".env"}
SKIP_EXTENSIONS = {
    ".py", ".js", ".ts", ".tsx", ".jsx", ".lock", ".css", ".scss", ".html",
    ".xml", ".sql", ".sh", ".bash", ".zsh", ".go", ".rs", ".java", ".c",
    ".cpp", ".h", ".hpp", ".rb", ".php", ".swift", ".kt", ".lua", ".csv",
}

CODE_PATTERNS = [
    re.compile(r"^\s*(import |from .+ import |require\(|const |let |var )"),
    re.compile(r"^\s*(def |class |function |async function |export )"),
    re.compile(r"^\s*(if\s*\(|for\s*\(|while\s*\(|switch\s*\(|try\s*\{)"),
    re.compile(r"^\s*[\}\]\);]+\s*$"),
    re.compile(r"^\s*@\w+"),
    re.compile(r'^\s*"[^"]+"\s*:\s*'),
    re.compile(r"^\s*\w+\s*=\s*[{\[\(\"']"),
]

SENSITIVE_BASENAME_REGEX = re.compile(
    r"(?ix)^("
    r"\.env(\..+)?"
    r"|\.netrc"
    r"|credentials(\..+)?"
    r"|secrets?(\..+)?"
    r"|passwords?(\..+)?"
    r"|id_(rsa|dsa|ecdsa|ed25519)(\.pub)?"
    r"|authorized_keys"
    r"|known_hosts"
    r"|.*\.(pem|key|p12|pfx|crt|cer|jks|keystore|asc|gpg)"
    r")$"
)
SENSITIVE_PATH_COMPONENTS = {".ssh", ".aws", ".gnupg", ".kube", ".docker"}
SENSITIVE_NAME_TOKENS = (
    "secret", "credential", "password", "passwd", "apikey", "accesskey",
    "token", "privatekey",
)

FRONTMATTER_REGEX = re.compile(r"\A(---\r?\n.*?\r?\n---\r?\n)", re.DOTALL)
FENCE_OPEN_REGEX = re.compile(r"^(\s{0,3})(`{3,}|~{3,})(.*)$")
HEADING_REGEX = re.compile(r"^(#{1,6})\s+(.*)", re.MULTILINE)
BULLET_REGEX = re.compile(r"^\s*[-*+]\s+", re.MULTILINE)
URL_REGEX = re.compile(r"https?://[^\s)]+")
PATH_REGEX = re.compile(r"(?:\./|\.\./|/|[A-Za-z]:\\)[\w\-/\\\.]+|[\w\-\.]+[/\\][\w\-/\\\.]+")


@dataclass
class ValidationResult:
    errors: list[str] = field(default_factory=list)
    warnings: list[str] = field(default_factory=list)

    @property
    def is_valid(self) -> bool:
        return not self.errors

    def add_error(self, message: str) -> None:
        self.errors.append(message)

    def add_warning(self, message: str) -> None:
        self.warnings.append(message)


def read_text(path: Path) -> str:
    return path.read_text(encoding="utf-8", errors="replace")


def write_json(payload: dict, exit_code: int = 0) -> None:
    print(json.dumps(payload, indent=2, sort_keys=True))
    raise SystemExit(exit_code)


def is_code_line(line: str) -> bool:
    return any(pattern.match(line) for pattern in CODE_PATTERNS)


def is_json_content(text: str) -> bool:
    try:
        json.loads(text)
        return True
    except (json.JSONDecodeError, ValueError):
        return False


def is_yaml_like(lines: list[str]) -> bool:
    indicators = 0
    non_empty = 0
    for line in lines[:30]:
        stripped = line.strip()
        if not stripped:
            continue
        non_empty += 1
        if stripped.startswith("---"):
            indicators += 1
        elif re.match(r"^\w[\w\s.-]*:\s", stripped):
            indicators += 1
        elif stripped.startswith("- ") and ":" in stripped:
            indicators += 1
    return non_empty > 0 and indicators / non_empty > 0.6


def detect_file_type(path: Path) -> str:
    ext = path.suffix.lower()
    if ext in COMPRESSIBLE_EXTENSIONS:
        return "natural_language"
    if ext in CONFIG_EXTENSIONS:
        return "config"
    if ext in SKIP_EXTENSIONS:
        return "code"
    if ext:
        return "unknown"
    try:
        text = read_text(path)
    except OSError:
        return "unknown"
    lines = text.splitlines()[:50]
    if is_json_content(text[:10000]) or is_yaml_like(lines):
        return "config"
    non_empty = [line for line in lines if line.strip()]
    if non_empty:
        code_lines = sum(1 for line in non_empty if is_code_line(line))
        if code_lines / len(non_empty) > 0.4:
            return "code"
    return "natural_language"


def is_sensitive_path(path: Path) -> bool:
    if SENSITIVE_BASENAME_REGEX.match(path.name):
        return True
    lowered_parts = {part.lower() for part in path.parts}
    if lowered_parts & SENSITIVE_PATH_COMPONENTS:
        return True
    normalized_name = re.sub(r"[_\-\s.]", "", path.name.lower())
    return any(token in normalized_name for token in SENSITIVE_NAME_TOKENS)


def should_compress(path: Path) -> bool:
    return path.is_file() and not path.name.endswith(".original.md") and detect_file_type(path) == "natural_language"


def extract_frontmatter(text: str) -> str:
    match = FRONTMATTER_REGEX.match(text)
    return match.group(1) if match else ""


def extract_headings(text: str) -> list[tuple[str, str]]:
    return [(level, title.strip()) for level, title in HEADING_REGEX.findall(text)]


def extract_code_blocks(text: str) -> list[str]:
    blocks: list[str] = []
    lines = text.split("\n")
    i = 0
    while i < len(lines):
        match = FENCE_OPEN_REGEX.match(lines[i])
        if not match:
            i += 1
            continue
        fence_char = match.group(2)[0]
        fence_len = len(match.group(2))
        block_lines = [lines[i]]
        i += 1
        closed = False
        while i < len(lines):
            close = FENCE_OPEN_REGEX.match(lines[i])
            if close and close.group(2)[0] == fence_char and len(close.group(2)) >= fence_len and close.group(3).strip() == "":
                block_lines.append(lines[i])
                closed = True
                i += 1
                break
            block_lines.append(lines[i])
            i += 1
        if closed:
            blocks.append("\n".join(block_lines))
    return blocks


def remove_fenced_blocks(text: str) -> str:
    blocks = extract_code_blocks(text)
    out = text
    for index, block in enumerate(blocks):
        out = out.replace(block, f"__FENCED_BLOCK_{index}__", 1)
    return out


def extract_inline_codes(text: str) -> list[str]:
    return re.findall(r"`([^`\n]+)`", remove_fenced_blocks(text))


def extract_urls(text: str) -> set[str]:
    return set(URL_REGEX.findall(text))


def extract_paths(text: str) -> set[str]:
    return set(PATH_REGEX.findall(text))


def count_bullets(text: str) -> int:
    return len(BULLET_REGEX.findall(text))


def validate_text(original: str, candidate: str) -> ValidationResult:
    result = ValidationResult()
    if not candidate.strip():
        result.add_error("candidate is empty or whitespace-only")
        return result
    if candidate.strip() == original.strip():
        result.add_warning("candidate is identical to original after trimming")

    if extract_frontmatter(original) != extract_frontmatter(candidate):
        result.add_error("YAML frontmatter changed or was not preserved exactly")

    original_headings = extract_headings(original)
    candidate_headings = extract_headings(candidate)
    if original_headings != candidate_headings:
        result.add_error("heading text, level, or order changed")

    if extract_code_blocks(original) != extract_code_blocks(candidate):
        result.add_error("fenced code blocks not preserved exactly")

    original_urls = extract_urls(original)
    candidate_urls = extract_urls(candidate)
    if original_urls != candidate_urls:
        result.add_error(f"URL mismatch: lost={sorted(original_urls - candidate_urls)}, added={sorted(candidate_urls - original_urls)}")

    original_inline = Counter(extract_inline_codes(original))
    candidate_inline = Counter(extract_inline_codes(candidate))
    if original_inline != candidate_inline:
        lost = []
        added = []
        for key, count in original_inline.items():
            if candidate_inline[key] < count:
                lost.append(f"{key} (lost {count - candidate_inline[key]} of {count})")
        for key, count in candidate_inline.items():
            if original_inline[key] < count:
                added.append(f"{key} (added {count - original_inline[key]})")
        if lost:
            result.add_error(f"inline code lost: {lost}")
        if added:
            result.add_warning(f"inline code added: {added}")

    original_paths = extract_paths(original)
    candidate_paths = extract_paths(candidate)
    if original_paths != candidate_paths:
        result.add_warning(f"path mismatch: lost={sorted(original_paths - candidate_paths)}, added={sorted(candidate_paths - original_paths)}")

    original_bullets = count_bullets(original)
    candidate_bullets = count_bullets(candidate)
    if original_bullets:
        diff = abs(original_bullets - candidate_bullets) / original_bullets
        if diff > 0.15:
            result.add_warning(f"bullet count changed by more than 15 percent: {original_bullets} -> {candidate_bullets}")

    return result


def find_workspace_root(start: Path) -> Path | None:
    markers = {"MANIFEST.json", "AGENTS.md", "CLAUDE.md", "GEMINI.md", ".git"}
    current = start.resolve()
    if current.is_file():
        current = current.parent
    for _ in range(64):
        if any((current / marker).exists() for marker in markers):
            return current
        if current.parent == current:
            return None
        current = current.parent
    return None


def platform_backup_root(path: Path) -> Path:
    workspace = find_workspace_root(path)
    if workspace:
        return workspace / ".tmp" / "memory-file-compressor" / "backups"
    if os.name == "nt" or sys.platform == "win32":
        base = Path(os.environ.get("LOCALAPPDATA") or (Path.home() / "AppData" / "Local"))
    else:
        base = Path(os.environ.get("XDG_DATA_HOME") or (Path.home() / ".local" / "share"))
    return base / "memory-file-compressor" / "backups"


def backup_path_for(path: Path, backup_root: Path | None = None) -> Path:
    resolved = path.resolve()
    root = backup_root or platform_backup_root(resolved)
    digest = hashlib.sha256(str(resolved.parent).encode("utf-8")).hexdigest()[:16]
    return root / digest / f"{resolved.stem}.original{resolved.suffix or '.txt'}"


def atomic_replace_text(path: Path, text: str) -> None:
    path = path.resolve()
    fd, temp_name = tempfile.mkstemp(prefix=f".{path.name}.", suffix=".tmp", dir=str(path.parent))
    temp_path = Path(temp_name)
    try:
        with os.fdopen(fd, "w", encoding="utf-8", errors="replace", newline="") as handle:
            handle.write(text)
            if not text.endswith("\n"):
                handle.write("\n")
        os.replace(temp_path, path)
    except Exception:
        try:
            temp_path.unlink()
        except OSError:
            pass
        raise


def inspect_path(path: Path) -> dict:
    exists = path.exists()
    file_type = detect_file_type(path) if exists and path.is_file() else "missing"
    text = read_text(path) if exists and path.is_file() else ""
    return {
        "path": str(path.resolve()),
        "exists": exists,
        "file_type": file_type,
        "compressible": exists and should_compress(path),
        "sensitive": exists and is_sensitive_path(path),
        "size_bytes": path.stat().st_size if exists and path.is_file() else 0,
        "backup_path": str(backup_path_for(path)) if exists else None,
        "protected_counts": {
            "frontmatter": 1 if extract_frontmatter(text) else 0,
            "headings": len(extract_headings(text)),
            "fenced_code_blocks": len(extract_code_blocks(text)),
            "inline_code_spans": len(extract_inline_codes(text)),
            "urls": len(extract_urls(text)),
            "paths": len(extract_paths(text)),
            "bullets": count_bullets(text),
        },
    }


def validate_files(original_path: Path, candidate_path: Path) -> dict:
    original = read_text(original_path)
    candidate = read_text(candidate_path)
    result = validate_text(original, candidate)
    return {
        "valid": result.is_valid,
        "errors": result.errors,
        "warnings": result.warnings,
        "original_bytes": len(original.encode("utf-8", errors="replace")),
        "candidate_bytes": len(candidate.encode("utf-8", errors="replace")),
        "byte_savings": len(original.encode("utf-8", errors="replace")) - len(candidate.encode("utf-8", errors="replace")),
    }


def apply_candidate(target: Path, candidate: Path, backup_root: Path | None, force_backup: bool) -> dict:
    target = target.resolve()
    candidate = candidate.resolve()
    if not target.exists() or not target.is_file():
        raise FileNotFoundError(f"target not found: {target}")
    if not candidate.exists() or not candidate.is_file():
        raise FileNotFoundError(f"candidate not found: {candidate}")
    if not should_compress(target):
        raise ValueError(f"target is not a supported natural-language memory file: {target}")
    if is_sensitive_path(target):
        raise ValueError(f"target path looks sensitive and will not be compressed: {target}")

    validation = validate_files(target, candidate)
    if not validation["valid"]:
        return {"applied": False, "validation": validation}

    original = read_text(target)
    compressed = read_text(candidate)
    backup = backup_path_for(target, backup_root)
    backup.parent.mkdir(parents=True, exist_ok=True)
    if backup.exists() and not force_backup:
        raise FileExistsError(f"backup already exists: {backup}")
    backup.write_text(original, encoding="utf-8", errors="replace", newline="")
    if read_text(backup) != original:
        try:
            backup.unlink()
        except OSError:
            pass
        raise RuntimeError(f"backup verification failed: {backup}")

    try:
        atomic_replace_text(target, compressed)
    except Exception:
        shutil.copyfile(backup, target)
        raise

    post_validation = validate_files(backup, target)
    if not post_validation["valid"]:
        shutil.copyfile(backup, target)
        raise RuntimeError("post-apply validation failed; original restored")

    return {
        "applied": True,
        "target": str(target),
        "backup": str(backup),
        "validation": validation,
        "post_validation": post_validation,
    }


def ensure_paths(paths: Iterable[Path]) -> None:
    for path in paths:
        if not path.exists():
            raise FileNotFoundError(str(path))


def main(argv: list[str]) -> int:
    parser = argparse.ArgumentParser(description="Inspect, validate, and apply compressed memory-file candidates.")
    sub = parser.add_subparsers(dest="command", required=True)

    inspect_parser = sub.add_parser("inspect")
    inspect_parser.add_argument("target", type=Path)

    validate_parser = sub.add_parser("validate")
    validate_parser.add_argument("original", type=Path)
    validate_parser.add_argument("candidate", type=Path)

    apply_parser = sub.add_parser("apply")
    apply_parser.add_argument("target", type=Path)
    apply_parser.add_argument("candidate", type=Path)
    apply_parser.add_argument("--backup-root", type=Path)
    apply_parser.add_argument("--force-backup", action="store_true")

    args = parser.parse_args(argv)
    try:
        if args.command == "inspect":
            write_json(inspect_path(args.target))
        if args.command == "validate":
            ensure_paths([args.original, args.candidate])
            payload = validate_files(args.original, args.candidate)
            write_json(payload, 0 if payload["valid"] else 1)
        if args.command == "apply":
            payload = apply_candidate(args.target, args.candidate, args.backup_root, args.force_backup)
            write_json(payload, 0 if payload.get("applied") else 1)
    except Exception as exc:
        write_json({"error": str(exc), "type": exc.__class__.__name__}, 2)
    return 0


if __name__ == "__main__":
    raise SystemExit(main(sys.argv[1:]))

