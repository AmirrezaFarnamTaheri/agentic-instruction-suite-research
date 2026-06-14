#!/usr/bin/env node
import { createHash } from 'node:crypto';
import { constants as fsConstants } from 'node:fs';
import fs from 'node:fs/promises';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const toolPath = fileURLToPath(import.meta.url);
const repoRoot = path.resolve(path.dirname(toolPath), '..');
const suiteRoot = path.join(repoRoot, 'unified-suite');

const textExtensions = new Set([
  '.md', '.mdc', '.ps1', '.json', '.jsonc', '.csv', '.txt', '.py', '.js', '.mjs', '.sh', '.yaml', '.yml'
]);

const profiles = {
  codex: ['AGENTS.md', 'CODEX.md', 'WORKSPACE_POLICY.md', 'MANIFEST.json', 'INDEX.md'],
  claude: ['CLAUDE.md', 'WORKSPACE_POLICY.md', 'MANIFEST.json', 'INDEX.md'],
  gemini: ['GEMINI.md', 'WORKSPACE_POLICY.md', 'MANIFEST.json', 'INDEX.md'],
  cursor: ['.cursor/rules/suite-router.mdc', 'WORKSPACE_POLICY.md', 'MANIFEST.json', 'INDEX.md'],
  cline: ['.clinerules/suite-router.md', 'WORKSPACE_POLICY.md', 'MANIFEST.json', 'INDEX.md'],
  windsurf: ['.windsurf/rules/suite-router.md', 'WORKSPACE_POLICY.md', 'MANIFEST.json', 'INDEX.md'],
  openhands: ['.openhands/repo.md', 'WORKSPACE_POLICY.md', 'MANIFEST.json', 'INDEX.md'],
  generic: ['CONVENTIONS.md', 'WORKSPACE_POLICY.md', 'MANIFEST.json', 'INDEX.md']
};

async function exists(target) {
  try {
    await fs.access(target, fsConstants.F_OK);
    return true;
  } catch {
    return false;
  }
}

async function readJson(target) {
  return JSON.parse(await fs.readFile(target, 'utf8'));
}

async function listFiles(root) {
  const out = [];
  async function walk(dir) {
    for (const entry of await fs.readdir(dir, { withFileTypes: true })) {
      const full = path.join(dir, entry.name);
      if (entry.isDirectory()) {
        await walk(full);
      } else if (entry.isFile()) {
        out.push(full);
      }
    }
  }
  await walk(root);
  return out;
}

async function sha256(target) {
  return createHash('sha256').update(await fs.readFile(target)).digest('hex').toUpperCase();
}

function rel(target) {
  return path.relative(repoRoot, target).split(path.sep).join('/');
}

function isInside(child, parent) {
  const relative = path.relative(parent, child);
  return Boolean(relative) && !relative.startsWith('..') && !path.isAbsolute(relative);
}

function add(results, severity, check, message) {
  results.push({ severity, check, message });
}

async function audit() {
  const results = [];
  const versionPath = path.join(suiteRoot, 'VERSION');
  const version = (await fs.readFile(versionPath, 'utf8')).trim();
  const required = [
    'unified-suite',
    'vendor/caveman',
    'docs',
    'tools',
    'reports',
    'LICENSE.md',
    'README.md',
    'package.json'
  ];
  const missing = [];
  for (const item of required) {
    if (!(await exists(path.join(repoRoot, item)))) missing.push(item);
  }
  if (missing.length) add(results, 'error', 'workspace_layout', `missing required paths: ${missing.join(', ')}`);
  else add(results, 'pass', 'workspace_layout', 'canonical source, vendor provenance, docs, tools, reports, and Node package metadata are present');

  const forbidden = ['skills', 'caveman-main', 'unified-suite/archives/archives.zip'];
  const presentForbidden = [];
  for (const item of forbidden) {
    if (await exists(path.join(repoRoot, item))) presentForbidden.push(item);
  }
  if (presentForbidden.length) add(results, 'error', 'source_boundary', `forbidden source-boundary paths present: ${presentForbidden.join(', ')}`);
  else add(results, 'pass', 'source_boundary', 'legacy source dumps and generated archive bundle are absent');

  const rootLicense = path.join(repoRoot, 'LICENSE.md');
  const suiteLicense = path.join(suiteRoot, 'LICENSE.md');
  const licenseText = await fs.readFile(rootLicense, 'utf8');
  if ((await sha256(rootLicense)) !== (await sha256(suiteLicense))) {
    add(results, 'error', 'license', 'root LICENSE.md does not match unified-suite/LICENSE.md');
  } else if (!licenseText.includes('GNU AFFERO GENERAL PUBLIC LICENSE') || !licenseText.includes('Version 3')) {
    add(results, 'error', 'license', 'AGPL v3 text not detected');
  } else {
    add(results, 'pass', 'license', 'root and suite AGPL v3 license files match');
  }

  const manifest = await readJson(path.join(suiteRoot, 'MANIFEST.json'));
  if (manifest.total_skills !== manifest.registry.length) {
    add(results, 'error', 'manifest', `total_skills=${manifest.total_skills} registry=${manifest.registry.length}`);
  } else {
    add(results, 'pass', 'manifest', `registry count matches total_skills=${manifest.total_skills}`);
  }

  const allFiles = await listFiles(repoRoot);
  const distRoot = path.join(repoRoot, 'dist');
  const vendorRoot = path.join(repoRoot, 'vendor');
  const archiveSprawl = allFiles.filter((file) => ['.zip', '.sha256'].includes(path.extname(file).toLowerCase()) && !isInside(file, distRoot));
  if (archiveSprawl.length) add(results, 'error', 'archive_sprawl', `loose archive/checksum files outside dist: ${archiveSprawl.map(rel).join(', ')}`);
  else add(results, 'pass', 'archive_sprawl', 'no loose archive/checksum files outside dist');

  const bomFiles = [];
  for (const file of allFiles) {
    if (!textExtensions.has(path.extname(file).toLowerCase()) || isInside(file, vendorRoot)) continue;
    const bytes = await fs.readFile(file);
    if (bytes.length >= 3 && bytes[0] === 0xef && bytes[1] === 0xbb && bytes[2] === 0xbf) bomFiles.push(rel(file));
  }
  if (bomFiles.length) add(results, 'error', 'text_bom', `UTF-8 BOM found outside vendor provenance: ${bomFiles.join(', ')}`);
  else add(results, 'pass', 'text_bom', 'active text files are UTF-8 without BOM');

  const zipPath = path.join(distRoot, `portable-coding-agent-skill-suite-${version}.zip`);
  const sidecarPath = `${zipPath}.sha256`;
  if (await exists(zipPath)) {
    const hash = await sha256(zipPath);
    const sidecar = (await fs.readFile(sidecarPath, 'utf8')).trim();
    if (!sidecar.startsWith(hash)) add(results, 'error', 'dist_hash', 'zip .sha256 sidecar does not match current zip');
    else add(results, 'pass', 'dist_hash', `zip sidecar matches SHA256 ${hash}`);
  } else {
    add(results, 'warning', 'dist_hash', 'release zip not present; run the release gate before publishing');
  }

  return summarize(results, version);
}

function normalizeText(value) {
  return String(value || '').toLowerCase();
}

function routePrompt(prompt, registry) {
  const text = normalizeText(prompt);
  let best = null;
  for (const entry of registry) {
    let score = 0;
    const anchor = normalizeText(entry.routing_anchor);
    if (anchor && text.includes(anchor)) score += 100;
    for (const keyword of entry.trigger_keywords || []) {
      const needle = normalizeText(keyword);
      if (needle && text.includes(needle)) score += needle === anchor ? 10 : 1;
    }
    if (!best || score > best.score || (score === best.score && entry.id < best.id)) {
      best = { id: entry.id, score };
    }
  }
  return best;
}

async function runEval() {
  const manifest = await readJson(path.join(suiteRoot, 'MANIFEST.json'));
  const cases = await readJson(path.join(suiteRoot, 'evals', 'routing-golden.json'));
  const failures = [];
  const rows = [];
  for (const testCase of cases.cases) {
    const routed = routePrompt(testCase.prompt, manifest.registry);
    const status = routed.id === testCase.expected_skill ? 'PASS' : 'FAIL';
    rows.push({ id: testCase.id, status, expected: testCase.expected_skill, actual: routed.id, score: routed.score });
    if (status === 'FAIL') failures.push(rows[rows.length - 1]);
  }
  return {
    status: failures.length ? 'FAIL' : 'PASS',
    total: cases.cases.length,
    failures,
    rows
  };
}

async function install(args) {
  const target = readFlag(args, '--target') || process.cwd();
  const apply = args.includes('--apply');
  const selected = (readFlag(args, '--profiles') || 'codex').split(',').map((item) => item.trim()).filter(Boolean);
  const unknown = selected.filter((profile) => !profiles[profile]);
  if (unknown.length) throw new Error(`Unknown profile(s): ${unknown.join(', ')}`);
  const files = [...new Set(selected.flatMap((profile) => profiles[profile]))];
  const operations = [];
  for (const item of files) {
    const source = path.join(suiteRoot, item);
    const destination = path.join(target, item);
    operations.push({ source: rel(source), destination, applied: false });
    if (apply) {
      await fs.mkdir(path.dirname(destination), { recursive: true });
      await fs.copyFile(source, destination);
      operations[operations.length - 1].applied = true;
    }
  }
  return {
    status: 'PASS',
    mode: apply ? 'apply' : 'dry-run',
    target,
    profiles: selected,
    operations
  };
}

async function buildSbom(args) {
  const outPath = readFlag(args, '--out');
  const version = (await fs.readFile(path.join(suiteRoot, 'VERSION'), 'utf8')).trim();
  const manifest = await readJson(path.join(suiteRoot, 'MANIFEST.json'));
  const packageJson = await readJson(path.join(repoRoot, 'package.json'));
  const created = process.env.SOURCE_DATE_EPOCH
    ? new Date(Number(process.env.SOURCE_DATE_EPOCH) * 1000).toISOString()
    : new Date().toISOString();
  const rootHash = createHash('sha256')
    .update(`${packageJson.name}@${version}:${manifest.total_skills}`)
    .digest('hex');

  const packages = [
    {
      name: packageJson.name,
      SPDXID: 'SPDXRef-Package-PortableSkillSuite',
      versionInfo: version,
      downloadLocation: 'NOASSERTION',
      filesAnalyzed: false,
      licenseConcluded: 'AGPL-3.0-only',
      licenseDeclared: 'AGPL-3.0-only',
      copyrightText: 'NOASSERTION',
      externalRefs: [
        {
          referenceCategory: 'PACKAGE-MANAGER',
          referenceType: 'purl',
          referenceLocator: `pkg:npm/${packageJson.name}@${version}`
        }
      ],
      checksums: [
        {
          algorithm: 'SHA256',
          checksumValue: rootHash
        }
      ]
    },
    {
      name: 'caveman',
      SPDXID: 'SPDXRef-Package-Vendor-Caveman',
      versionInfo: 'NOASSERTION',
      downloadLocation: 'NOASSERTION',
      filesAnalyzed: false,
      licenseConcluded: 'MIT',
      licenseDeclared: 'MIT',
      copyrightText: 'Copyright (c) 2026 Julius Brussee'
    }
  ];

  for (const entry of manifest.registry) {
    packages.push({
      name: entry.id,
      SPDXID: `SPDXRef-Skill-${entry.id.replace(/[^A-Za-z0-9.-]/g, '-')}`,
      versionInfo: version,
      downloadLocation: 'NOASSERTION',
      filesAnalyzed: false,
      licenseConcluded: 'AGPL-3.0-only',
      licenseDeclared: 'AGPL-3.0-only',
      copyrightText: 'NOASSERTION',
      summary: entry.description
    });
  }

  const relationships = [
    {
      spdxElementId: 'SPDXRef-DOCUMENT',
      relationshipType: 'DESCRIBES',
      relatedSpdxElement: 'SPDXRef-Package-PortableSkillSuite'
    },
    {
      spdxElementId: 'SPDXRef-Package-PortableSkillSuite',
      relationshipType: 'CONTAINS',
      relatedSpdxElement: 'SPDXRef-Package-Vendor-Caveman'
    },
    ...manifest.registry.map((entry) => ({
      spdxElementId: 'SPDXRef-Package-PortableSkillSuite',
      relationshipType: 'CONTAINS',
      relatedSpdxElement: `SPDXRef-Skill-${entry.id.replace(/[^A-Za-z0-9.-]/g, '-')}`
    }))
  ];

  const document = {
    spdxVersion: 'SPDX-2.3',
    dataLicense: 'CC0-1.0',
    SPDXID: 'SPDXRef-DOCUMENT',
    name: `${packageJson.name}-${version}`,
    documentNamespace: `https://example.invalid/spdx/${packageJson.name}-${version}-${rootHash.slice(0, 16)}`,
    creationInfo: {
      created,
      creators: ['Tool: portable-suite sbom']
    },
    packages,
    relationships
  };

  if (outPath) {
    const destination = path.resolve(repoRoot, outPath);
    await fs.mkdir(path.dirname(destination), { recursive: true });
    await fs.writeFile(destination, `${JSON.stringify(document, null, 2)}\n`, 'utf8');
  }
  return document;
}

function readFlag(args, name) {
  const index = args.indexOf(name);
  return index === -1 ? '' : args[index + 1] || '';
}

function summarize(results, version) {
  const errors = results.filter((item) => item.severity === 'error');
  const warnings = results.filter((item) => item.severity === 'warning');
  return {
    status: errors.length ? 'FAIL' : warnings.length ? 'PASS_WITH_WARNINGS' : 'PASS',
    version,
    errors: errors.length,
    warnings: warnings.length,
    checks: results
  };
}

function print(result) {
  process.stdout.write(`${JSON.stringify(result, null, 2)}\n`);
}

async function main() {
  const [command = 'help', ...args] = process.argv.slice(2);
  if (command === 'audit') {
    const result = await audit();
    print(result);
    if (result.status === 'FAIL') process.exitCode = 1;
  } else if (command === 'eval') {
    const result = await runEval();
    print(result);
    if (result.status === 'FAIL') process.exitCode = 1;
  } else if (command === 'install') {
    print(await install(args));
  } else if (command === 'sbom') {
    print(await buildSbom(args));
  } else {
    process.stdout.write('Usage: portable-suite <audit|eval|sbom|install --target DIR --profiles codex,cursor --apply>\n');
    process.exitCode = command === 'help' ? 0 : 1;
  }
}

main().catch((error) => {
  process.stderr.write(`${error.stack || error.message}\n`);
  process.exitCode = 1;
});
