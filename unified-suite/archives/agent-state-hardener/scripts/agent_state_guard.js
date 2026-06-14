#!/usr/bin/env node
'use strict';

const crypto = require('crypto');
const fs = require('fs');
const os = require('os');
const path = require('path');

const MAX_FLAG_BYTES = 256;

function stripJsonComments(source) {
  if (typeof source !== 'string') return source;
  let out = '';
  let inString = false;
  let stringChar = '';
  let inLine = false;
  let inBlock = false;
  for (let i = 0; i < source.length; i++) {
    const char = source[i];
    const next = i + 1 < source.length ? source[i + 1] : '';
    if (inLine) {
      if (char === '\n') {
        inLine = false;
        out += char;
      }
      continue;
    }
    if (inBlock) {
      if (char === '*' && next === '/') {
        inBlock = false;
        i++;
      }
      continue;
    }
    if (inString) {
      out += char;
      if (char === '\\') {
        if (i + 1 < source.length) out += source[++i];
        continue;
      }
      if (char === stringChar) inString = false;
      continue;
    }
    if (char === '"' || char === "'") {
      inString = true;
      stringChar = char;
      out += char;
      continue;
    }
    if (char === '/' && next === '/') {
      inLine = true;
      i++;
      continue;
    }
    if (char === '/' && next === '*') {
      inBlock = true;
      i++;
      continue;
    }
    out += char;
  }
  return out.replace(/,(\s*[}\]])/g, '$1');
}

function readSettings(filePath) {
  if (!fs.existsSync(filePath)) return { settings: {}, parseMode: 'missing' };
  const raw = fs.readFileSync(filePath, 'utf8');
  if (!raw.trim()) return { settings: {}, parseMode: 'empty' };
  try {
    return { settings: JSON.parse(raw), parseMode: 'json' };
  } catch (_) {
    return { settings: JSON.parse(stripJsonComments(raw)), parseMode: 'jsonc' };
  }
}

function writeSettingsAtomic(filePath, settings) {
  const dir = path.dirname(filePath);
  fs.mkdirSync(dir, { recursive: true });
  const temp = path.join(dir, `.${path.basename(filePath)}.${process.pid}.${crypto.randomBytes(4).toString('hex')}.tmp`);
  fs.writeFileSync(temp, JSON.stringify(settings, null, 2) + '\n', { mode: 0o600 });
  fs.renameSync(temp, filePath);
}

function validateHookFields(settings) {
  const report = { droppedEvents: [], droppedEntries: 0, droppedHooks: 0 };
  if (!settings || typeof settings !== 'object') return report;
  if (!settings.hooks || typeof settings.hooks !== 'object') return report;
  for (const eventName of Object.keys(settings.hooks)) {
    const entries = settings.hooks[eventName];
    if (!Array.isArray(entries)) {
      delete settings.hooks[eventName];
      report.droppedEvents.push(eventName);
      continue;
    }
    const validEntries = [];
    for (const entry of entries) {
      if (!entry || typeof entry !== 'object' || !Array.isArray(entry.hooks)) {
        report.droppedEntries++;
        continue;
      }
      const validHooks = [];
      for (const hook of entry.hooks) {
        if (!hook || typeof hook !== 'object') {
          report.droppedHooks++;
          continue;
        }
        if (hook.type === 'command' && typeof hook.command === 'string' && hook.command.length > 0) {
          validHooks.push(hook);
        } else if (hook.type === 'agent' && typeof hook.prompt === 'string' && hook.prompt.length > 0) {
          validHooks.push(hook);
        } else {
          report.droppedHooks++;
        }
      }
      if (validHooks.length) {
        entry.hooks = validHooks;
        validEntries.push(entry);
      } else {
        report.droppedEntries++;
      }
    }
    if (validEntries.length) settings.hooks[eventName] = validEntries;
    else delete settings.hooks[eventName];
  }
  if (settings.hooks && Object.keys(settings.hooks).length === 0) delete settings.hooks;
  return report;
}

function tokenizeCommand(command) {
  const out = [];
  const re = /"([^"]*)"|'([^']*)'|(\S+)/g;
  let match;
  while ((match = re.exec(command)) !== null) out.push(match[1] ?? match[2] ?? match[3]);
  return out;
}

function pruneOrphanedManagedHooks(settings, options) {
  const marker = options.marker || '';
  const baseDir = options.baseDir || path.dirname(options.filePath || process.cwd());
  const managedBasenames = new Set((options.managedBasenames || '').split(',').map(s => s.trim()).filter(Boolean));
  const report = { removedEntries: 0, removedStatusLine: false, removedCommands: [] };
  if (!settings || typeof settings !== 'object' || !settings.hooks) return report;

  function isMissingManagedCommand(command) {
    if (typeof command !== 'string') return false;
    if (marker && !command.includes(marker)) return false;
    for (const token of tokenizeCommand(command)) {
      const basename = path.basename(token);
      if (managedBasenames.size && !managedBasenames.has(basename)) continue;
      if (!managedBasenames.size && marker && !basename.includes(marker)) continue;
      const target = path.isAbsolute(token) ? token : path.join(baseDir, token);
      if (!fs.existsSync(target)) return { command, basename };
    }
    return false;
  }

  for (const eventName of Object.keys(settings.hooks || {})) {
    const entries = Array.isArray(settings.hooks[eventName]) ? settings.hooks[eventName] : [];
    const kept = [];
    for (const entry of entries) {
      const missing = entry.hooks && entry.hooks.find(hook => isMissingManagedCommand(hook.command));
      if (missing) {
        const detail = isMissingManagedCommand(missing.command);
        report.removedEntries++;
        report.removedCommands.push({ event: eventName, basename: detail.basename });
      } else {
        kept.push(entry);
      }
    }
    if (kept.length) settings.hooks[eventName] = kept;
    else delete settings.hooks[eventName];
  }
  if (settings.hooks && Object.keys(settings.hooks).length === 0) delete settings.hooks;

  if (settings.statusLine && typeof settings.statusLine.command === 'string') {
    const missing = isMissingManagedCommand(settings.statusLine.command);
    if (missing) {
      delete settings.statusLine;
      report.removedStatusLine = true;
      report.removedCommands.push({ event: 'statusLine', basename: missing.basename });
    }
  }
  return report;
}

function resolveSafeParent(filePath) {
  const dir = path.dirname(filePath);
  fs.mkdirSync(dir, { recursive: true });
  const lstat = fs.lstatSync(dir);
  if (!lstat.isSymbolicLink()) return dir;
  const realDir = fs.realpathSync(dir);
  const realStat = fs.statSync(realDir);
  if (!realStat.isDirectory()) throw new Error('parent symlink target is not a directory');
  if (typeof process.getuid === 'function') {
    if (realStat.uid !== process.getuid()) throw new Error('parent symlink target is not owned by current user');
  } else {
    const home = path.resolve(os.homedir()).toLowerCase();
    const resolved = path.resolve(realDir).toLowerCase();
    if (resolved !== home && !resolved.startsWith(home + path.sep)) {
      throw new Error('parent symlink target is outside home directory');
    }
  }
  return realDir;
}

function safeWriteFlag(filePath, value, allowedValues) {
  const normalized = String(value).trim();
  if (!allowedValues.has(normalized)) throw new Error(`value not in allowed set: ${normalized}`);
  const realDir = resolveSafeParent(filePath);
  const realPath = path.join(realDir, path.basename(filePath));
  try {
    const st = fs.lstatSync(realPath);
    if (st.isSymbolicLink()) throw new Error('flag target is a symlink');
  } catch (error) {
    if (error.code && error.code !== 'ENOENT') throw error;
    if (!error.code && error.message) throw error;
  }
  const temp = path.join(realDir, `.${path.basename(filePath)}.${process.pid}.${Date.now()}.tmp`);
  const flags = fs.constants.O_WRONLY | fs.constants.O_CREAT | fs.constants.O_EXCL | (fs.constants.O_NOFOLLOW || 0);
  let fd;
  try {
    fd = fs.openSync(temp, flags, 0o600);
    fs.writeSync(fd, normalized);
    try { fs.fchmodSync(fd, 0o600); } catch (_) {}
  } finally {
    if (fd !== undefined) fs.closeSync(fd);
  }
  fs.renameSync(temp, realPath);
  return realPath;
}

function safeReadFlag(filePath, allowedValues) {
  let st;
  try {
    st = fs.lstatSync(filePath);
  } catch (_) {
    return { exists: false, value: null, valid: false };
  }
  if (st.isSymbolicLink()) return { exists: true, value: null, valid: false, error: 'flag target is symlink' };
  if (!st.isFile()) return { exists: true, value: null, valid: false, error: 'flag target is not file' };
  if (st.size > MAX_FLAG_BYTES) return { exists: true, value: null, valid: false, error: 'flag exceeds size cap' };
  const flags = fs.constants.O_RDONLY | (fs.constants.O_NOFOLLOW || 0);
  let fd;
  let raw;
  try {
    fd = fs.openSync(filePath, flags);
    raw = fs.readFileSync(fd, 'utf8');
  } finally {
    if (fd !== undefined) fs.closeSync(fd);
  }
  const value = raw.trim();
  return { exists: true, value: allowedValues.has(value) ? value : null, valid: allowedValues.has(value), rawBytes: st.size };
}

function parseArgs(argv) {
  const args = { _: [] };
  for (let i = 0; i < argv.length; i++) {
    const arg = argv[i];
    if (arg.startsWith('--')) {
      const key = arg.slice(2);
      if (key === 'apply') args.apply = true;
      else args[key] = argv[++i];
    } else {
      args._.push(arg);
    }
  }
  return args;
}

function allowedSet(value) {
  return new Set(String(value || '').split(',').map(s => s.trim()).filter(Boolean));
}

function output(payload, code) {
  console.log(JSON.stringify(payload, null, 2));
  process.exitCode = code || 0;
}

function main(argv) {
  const args = parseArgs(argv);
  const command = args._[0];
  if (!command || command === 'help' || command === '--help') {
    output({ usage: 'agent_state_guard.js inspect-settings|repair-settings|read-flag|write-flag ...' }, 0);
    return;
  }

  if (command === 'inspect-settings' || command === 'repair-settings') {
    const filePath = args._[1];
    if (!filePath) throw new Error('settings path required');
    const parsed = readSettings(filePath);
    const settings = parsed.settings;
    const validation = validateHookFields(settings);
    const prune = pruneOrphanedManagedHooks(settings, {
      marker: args.marker || '',
      managedBasenames: args['managed-basenames'] || '',
      baseDir: args['base-dir'] || path.dirname(path.resolve(filePath)),
      filePath,
    });
    const changed = validation.droppedEvents.length || validation.droppedEntries || validation.droppedHooks || prune.removedEntries || prune.removedStatusLine;
    if (command === 'repair-settings' && args.apply) writeSettingsAtomic(filePath, settings);
    output({
      path: path.resolve(filePath),
      parseMode: parsed.parseMode,
      valid: true,
      changed: Boolean(changed),
      applied: command === 'repair-settings' && Boolean(args.apply),
      validation,
      prune,
      hookEvents: settings.hooks ? Object.keys(settings.hooks) : [],
      hasStatusLine: Boolean(settings.statusLine),
    }, 0);
    return;
  }

  if (command === 'read-flag') {
    const filePath = args._[1];
    const allowed = allowedSet(args.allowed);
    if (!filePath || !allowed.size) throw new Error('read-flag requires path and --allowed value1,value2');
    output({ path: path.resolve(filePath), ...safeReadFlag(filePath, allowed) }, 0);
    return;
  }

  if (command === 'write-flag') {
    const filePath = args._[1];
    const value = args._[2];
    const allowed = allowedSet(args.allowed);
    if (!filePath || value === undefined || !allowed.size) throw new Error('write-flag requires path, value, and --allowed value1,value2');
    const writtenPath = safeWriteFlag(filePath, value, allowed);
    output({ path: path.resolve(filePath), writtenPath, written: true, readback: safeReadFlag(writtenPath, allowed) }, 0);
    return;
  }

  throw new Error(`unknown command: ${command}`);
}

if (require.main === module) {
  try {
    main(process.argv.slice(2));
  } catch (error) {
    output({ error: error.message, type: error.name }, 2);
  }
}

module.exports = {
  stripJsonComments,
  readSettings,
  validateHookFields,
  pruneOrphanedManagedHooks,
  safeWriteFlag,
  safeReadFlag,
};

