#!/usr/bin/env node
'use strict';

const fs = require('fs');

const FILLERS = /\b(?:just|really|basically|actually|simply|quite|very|essentially|literally|generally)\b/gi;
const PLEASANTRIES = /\b(?:please|kindly|thank you|thanks|sure|certainly|of course|happy to|i'?d be happy)\b[,.]?\s*/gi;
const HEDGES = /\b(?:perhaps|maybe|might|could potentially|would like to|i think|in my opinion|it seems|it appears)\b\s*/gi;
const LEADERS = /^(?:i'?ll|i will|i can|i'?d|you can|we will|we can|let me|let'?s)\s+/gim;
const ARTICLES = /\b(?:a|an|the)\s+(?=[a-z])/gi;

const PROTECTED_PATTERNS = [
  /```[\s\S]*?```/g,
  /`[^`\n]+`/g,
  /\bhttps?:\/\/\S+/gi,
  /\b[\w.-]*[\/\\][\w.\/\\-]+/g,
  /\b[A-Z][A-Za-z0-9]*(?:_[A-Z][A-Za-z0-9]*)+\b/g,
  /\b\w+\.\w+(?:\.\w+)*\(\)?/g,
  /[A-Za-z_][A-Za-z0-9_]*\s*\([^)]*\)/g,
  /\b\d+\.\d+\.\d+\b/g,
];

function makeSentinelPrefix(text) {
  let prefix = '__MCP_PRESERVE_SEGMENT_';
  while (text.includes(prefix)) prefix = `_${prefix}`;
  return prefix;
}

function withProtectedSegments(text, transform) {
  const segments = [];
  const prefix = makeSentinelPrefix(text);
  let working = text;
  for (const re of PROTECTED_PATTERNS) {
    working = working.replace(re, match => {
      const index = segments.length;
      segments.push(match);
      return `${prefix}${index}__`;
    });
  }
  let output = transform(working);
  for (let index = 0; index < segments.length; index++) {
    output = output.split(`${prefix}${index}__`).join(segments[index]);
  }
  return output;
}

function compressProse(text) {
  let value = text;
  value = value.replace(LEADERS, '');
  value = value.replace(PLEASANTRIES, '');
  value = value.replace(HEDGES, '');
  value = value.replace(FILLERS, '');
  value = value.replace(ARTICLES, '');
  value = value.replace(/\bin order to\b/gi, 'to');
  value = value.replace(/\bmake sure to\b/gi, '');
  value = value.replace(/[ \t]{2,}/g, ' ');
  value = value.replace(/\s+([,.;:!?])/g, '$1');
  value = value.replace(/\n{3,}/g, '\n\n');
  value = value.replace(/(^|[.!?]\s+)([a-z])/g, (_, pre, char) => pre + char.toUpperCase());
  return value.trim();
}

function compressText(text) {
  if (typeof text !== 'string' || text.length === 0) {
    return { compressed: text, before: typeof text === 'string' ? text.length : 0, after: typeof text === 'string' ? text.length : 0 };
  }
  const compressed = withProtectedSegments(text, compressProse);
  return { compressed, before: text.length, after: compressed.length };
}

function compressDescriptionsInPlace(value, fieldNames, stats, pathParts) {
  const fields = new Set(fieldNames || ['description']);
  const currentPath = pathParts || [];
  if (!value || typeof value !== 'object') return;
  if (Array.isArray(value)) {
    value.forEach((item, index) => compressDescriptionsInPlace(item, fields, stats, currentPath.concat(String(index))));
    return;
  }
  for (const [key, child] of Object.entries(value)) {
    if (fields.has(key) && typeof child === 'string') {
      const result = compressText(child);
      value[key] = result.compressed;
      stats.fieldsSeen += 1;
      stats.before += result.before;
      stats.after += result.after;
      if (result.compressed !== child) {
        stats.fieldsChanged += 1;
        stats.changedPaths.push(currentPath.concat(key).join('.'));
      }
    } else if (child && typeof child === 'object') {
      compressDescriptionsInPlace(child, fields, stats, currentPath.concat(key));
    }
  }
}

function parseArgs(argv) {
  const args = { fields: ['description'], text: null, pretty: true };
  for (let i = 0; i < argv.length; i++) {
    const arg = argv[i];
    if (arg === '--fields') {
      args.fields = String(argv[++i] || '').split(',').map(s => s.trim()).filter(Boolean);
    } else if (arg === '--text') {
      args.text = String(argv[++i] || '');
    } else if (arg === '--compact') {
      args.pretty = false;
    } else if (arg === '--help' || arg === '-h') {
      args.help = true;
    } else {
      throw new Error(`unknown argument: ${arg}`);
    }
  }
  if (!args.fields.length) args.fields = ['description'];
  return args;
}

function readStdin() {
  try {
    return fs.readFileSync(0, 'utf8');
  } catch (_) {
    return '';
  }
}

function main(argv) {
  const args = parseArgs(argv);
  if (args.help) {
    console.log('Usage: node compress_mcp_descriptions.js [--fields description,summary] [--text "..."] [--compact] < payload.json');
    return 0;
  }

  if (args.text !== null) {
    const result = compressText(args.text);
    console.log(JSON.stringify({ mode: 'text', result }, null, args.pretty ? 2 : 0));
    return 0;
  }

  const input = readStdin();
  if (!input.trim()) {
    console.log(JSON.stringify({ mode: 'empty', result: '', stats: { before: 0, after: 0, fieldsSeen: 0, fieldsChanged: 0, changedPaths: [] } }, null, args.pretty ? 2 : 0));
    return 0;
  }

  let parsed;
  try {
    parsed = JSON.parse(input);
  } catch (_) {
    const result = compressText(input);
    console.log(JSON.stringify({ mode: 'text', result }, null, args.pretty ? 2 : 0));
    return 0;
  }

  const stats = { before: 0, after: 0, fieldsSeen: 0, fieldsChanged: 0, changedPaths: [] };
  compressDescriptionsInPlace(parsed, args.fields, stats, []);
  stats.bytesSaved = stats.before - stats.after;
  stats.savingsRatio = stats.before > 0 ? Number((stats.bytesSaved / stats.before).toFixed(4)) : 0;
  console.log(JSON.stringify({ mode: 'json', fields: args.fields, stats, result: parsed }, null, args.pretty ? 2 : 0));
  return 0;
}

if (require.main === module) {
  try {
    process.exitCode = main(process.argv.slice(2));
  } catch (error) {
    console.error(JSON.stringify({ error: error.message }, null, 2));
    process.exitCode = 2;
  }
}

module.exports = { compressText, compressDescriptionsInPlace, withProtectedSegments };

