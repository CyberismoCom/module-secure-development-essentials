#!/usr/bin/env node
// SPDX-FileCopyrightText: Cyberismo Ltd and contributors
// SPDX-License-Identifier: AGPL-3.0-only

// Runs tests that check the rendered text of reports.
//
// Logic tests cannot read the result fields of a report query. These tests render
// a report with `cyberismo report` and check its text. Each case in
// tests/reportCases is a JSON file:
//
//   {
//     "description": "what the case checks",
//     "set": { "<card key>": { "workflowState": "Open" } },
//     "add": { "<new card key>": { "parent": "<card key>", "metadata": { ... } } },
//     "report": { "name": "secdeva/reports/activityStatus", "parameters": { ... } },
//     "contains": ["text that must be in the output"],
//     "notContains": ["text that must not be in the output"],
//     "inOrder": ["text that must come first", "text that must come after it"],
//     "includesReports": [{ "name": "secdeva/reports/xref", "parameters": { ... } }]
//   }
//
// Only "description" and "report" are required. The runner renders the report on a
// temporary copy of the module, after it adds the cards of "add" and sets the
// listed metadata of the listed cards. "includesReports" checks that the output has
// the whole output of another report, apart from empty lines. Use it when a report
// has the content of another report in its own query and text.
//
// usage: node tests/run-report-tests.mjs [case ...]
// Requires the cyberismo CLI. Exits with 1 if a test fails.

import { execFileSync } from 'node:child_process';
import { cpSync, mkdirSync, mkdtempSync, readFileSync, readdirSync, rmSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join, dirname, basename } from 'node:path';
import { fileURLToPath } from 'node:url';

const moduleRoot = join(dirname(fileURLToPath(import.meta.url)), '..');
const casesFolder = join(moduleRoot, 'tests', 'reportCases');

// the folder of each card, by card key
function cardFolders(root) {
  const folders = new Map();
  const walk = (folder) => {
    for (const entry of readdirSync(folder, { withFileTypes: true })) {
      if (!entry.isDirectory()) continue;
      const path = join(folder, entry.name);
      folders.set(entry.name, path);
      walk(path);
    }
  };
  walk(join(root, 'cardRoot'));
  return folders;
}

// renders a report on the copy, and returns its text
function render(copy, report) {
  const parametersFile = join(copy, 'report-test-parameters.json');
  writeFileSync(parametersFile, JSON.stringify(report));
  try {
    return execFileSync('cyberismo', ['report', parametersFile, '-p', copy], {
      maxBuffer: 1 << 28,
      stdio: ['ignore', 'pipe', 'pipe'],
    }).toString();
  } catch (error) {
    throw new Error(
      `the report ${report.name} did not run: ${(error.stderr?.toString() || error.message).trim()}`,
    );
  }
}

const withoutEmptyLines = (text) =>
  text
    .split('\n')
    .map((line) => line.trimEnd())
    .filter((line) => line !== '')
    .join('\n');

const wanted = process.argv.slice(2);
const files = readdirSync(casesFolder)
  .filter((file) => file.endsWith('.json'))
  .filter((file) => wanted.length === 0 || wanted.includes(basename(file, '.json')));

let failed = 0;
for (const file of files) {
  const testCase = JSON.parse(readFileSync(join(casesFolder, file), 'utf8'));
  console.log(`\n${basename(file, '.json')}: ${testCase.description}`);
  const copy = mkdtempSync(join(tmpdir(), 'secdeva-report-'));
  try {
    cpSync(moduleRoot, copy, {
      recursive: true,
      filter: (source) => !/[\\/](\.git|\.claude|node_modules)$/.test(source),
    });
    const folders = cardFolders(copy);
    const errors = [];
    for (const [key, card] of Object.entries(testCase.add ?? {})) {
      if (!folders.has(card.parent)) {
        errors.push(`parent of the new card not found: ${card.parent}`);
        continue;
      }
      const folder = join(folders.get(card.parent), 'c', key);
      mkdirSync(folder, { recursive: true });
      writeFileSync(join(folder, 'index.json'), JSON.stringify(card.metadata, null, 4));
      writeFileSync(join(folder, 'index.adoc'), '');
      folders.set(key, folder);
    }
    for (const [key, metadata] of Object.entries(testCase.set ?? {})) {
      if (!folders.has(key)) {
        errors.push(`card to change not found: ${key}`);
        continue;
      }
      const metadataFile = join(folders.get(key), 'index.json');
      const card = JSON.parse(readFileSync(metadataFile, 'utf8'));
      writeFileSync(metadataFile, JSON.stringify({ ...card, ...metadata }, null, 4));
    }
    let output = '';
    if (errors.length === 0) {
      try {
        output = render(copy, testCase.report);
      } catch (error) {
        errors.push(error.message);
      }
    }
    if (errors.length === 0) {
      for (const text of testCase.contains ?? []) {
        if (!output.includes(text)) errors.push(`missing: ${text}`);
      }
      for (const text of testCase.notContains ?? []) {
        if (output.includes(text)) errors.push(`present: ${text}`);
      }
      let position = 0;
      for (const text of testCase.inOrder ?? []) {
        const found = output.indexOf(text, position);
        if (found === -1) errors.push(`missing or not in order: ${text}`);
        else position = found + text.length;
      }
      for (const report of testCase.includesReports ?? []) {
        try {
          const included = withoutEmptyLines(render(copy, report));
          if (included === '') errors.push(`the report ${report.name} has no output`);
          else if (!withoutEmptyLines(output).includes(included)) {
            errors.push(`the output does not have the content of ${report.name}`);
          }
        } catch (error) {
          errors.push(error.message);
        }
      }
    }
    if (errors.length === 0) {
      console.log('  PASS');
    } else {
      for (const error of errors) console.log(`  FAIL  ${error}`);
      failed++;
    }
  } finally {
    rmSync(copy, { recursive: true, force: true });
  }
}

console.log(`\n${files.length - failed} passed, ${failed} failed`);
process.exit(failed === 0 ? 0 : 1);
