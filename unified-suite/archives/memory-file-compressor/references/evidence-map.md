# Evidence Map: Memory File Compressor

## Donor Evidence

| Donor artifact | Useful pattern | Port decision |
|---|---|---|
| `vendor/caveman/skills/caveman-compress/SKILL.md` | Compression boundaries for code blocks, inline code, URLs, paths, headings, commands, and frontmatter. | Retained as neutral memory-file compression guidance. |
| `vendor/caveman/skills/caveman-compress/scripts/compress.py` | Sensitive path refusal, backup verification before overwrite, no-op/empty-output refusal, out-of-tree backup strategy. | Converted into deterministic guard operations without hidden LLM calls. |
| `vendor/caveman/skills/caveman-compress/scripts/validate.py` | Protected-region extraction and validation of headings, code blocks, URLs, paths, bullets, and inline code. | Ported into `memory_file_guard.py` with JSON output and apply mode. |
| `vendor/caveman/tests/test_compress_safety.py` | Regression coverage for empty output, identity output, backup write verification, and out-of-tree backup placement. | Converted into validation expectations in the skill checklist. |

## Suite Integration

- Category: token reduction and context management.
- Required preflight: `secret-leak-checker`.
- Conditional consult: `context-compressor`.
- Postcheck: `verify-after-change`.

