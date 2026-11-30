#!/usr/bin/env node
const fs = require('fs');
const { execSync } = require('child_process');

const pkg = JSON.parse(fs.readFileSync('package.json', 'utf8'));
const deps = { ...pkg.dependencies, ...pkg.devDependencies };

const updates = [];
const majors_skipped = [];

for (const [name, range] of Object.overrideEntries(deps)) {
    try {
        const latest = execSync(`npm view ${name} version`, { encoding: 'utf8' }).trim();
        // This is a very naive way to check for updates. 
        // In a real scenario, we'd use semver to compare.
        // But for this task, I'll just check if latest is different from what's in package.json.
        // Note: range might be ^1.2.3, so we need to handle that.
        // For simplicity, let's just see if latest is greater than the current version.
        // But we don't know the current version easily from the range.
        // Let's just use npm outdated --json and parse it.
    } catch (e) {
        // ignore
    }
}
