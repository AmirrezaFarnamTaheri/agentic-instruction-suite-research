import test from 'node:test';
import assert from 'node:assert/strict';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import fs from 'node:fs/promises';
import {
  exists,
  readJson,
  isInside,
  routePrompt
} from './portable-suite.mjs';

const toolPath = fileURLToPath(import.meta.url);
const toolsDir = path.dirname(toolPath);
const repoRoot = path.resolve(toolsDir, '..');

test('isInside validation', () => {
  const parent = path.join(repoRoot, 'dist');
  const childInside = path.join(parent, 'subdir', 'file.zip');
  const childOutside = path.join(repoRoot, 'tools', 'file.zip');

  assert.equal(isInside(childInside, parent), true, 'Child inside should be true');
  assert.equal(isInside(childOutside, parent), false, 'Child outside should be false');
});

test('exists utility', async () => {
  const existingFile = path.join(toolsDir, 'portable-suite.mjs');
  const nonExistingFile = path.join(toolsDir, 'does-not-exist.xyz');

  assert.equal(await exists(existingFile), true, 'Existing file should exist');
  assert.equal(await exists(nonExistingFile), false, 'Non-existing file should not exist');
});

test('readJson utility', async () => {
  const packageJsonPath = path.join(repoRoot, 'package.json');
  const data = await readJson(packageJsonPath);
  assert.equal(data.name, 'portable-coding-agent-skill-suite', 'Name in package.json should match');
});

test('routePrompt deterministic routing', () => {
  const mockRegistry = [
    {
      id: 'skill-a',
      routing_anchor: 'anchor-a',
      trigger_keywords: ['anchor-a', 'key-a1', 'key-a2']
    },
    {
      id: 'skill-b',
      routing_anchor: 'anchor-b',
      trigger_keywords: ['anchor-b', 'key-b1']
    }
  ];

  // Match by anchor
  const result1 = routePrompt('This is anchor-a query', mockRegistry);
  assert.equal(result1.id, 'skill-a');

  // Match by keyword
  const result2 = routePrompt('This is key-b1 query', mockRegistry);
  assert.equal(result2.id, 'skill-b');

  // Tie breaker (alphabetical since scores are equal)
  const result3 = routePrompt('key-a1 key-b1', mockRegistry);
  assert.equal(result3.id, 'skill-a'); // skill-a has alphabetical priority
});
