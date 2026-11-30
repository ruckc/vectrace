#!/usr/bin/env bash
set -e

echo "### NPM Dependencies ###"
pkg_file="package.json"
if [ -f "$pkg_file" ]; then
  node -e '
const fs = require("fs");
const { execSync } = require("child_process");
const pkg = JSON.parse(fs.readFileSync("package.json", "utf8"));
const deps = { ...pkg.dependencies, ...pkg.devDependencies };

for (const name in deps) {
  try {
    const currentRange = deps[name];
    const latest = execSync(`npm view ${name} version`, { encoding: "utf8" }).trim();
    console.log(`${name} ${currentRange} -> ${latest}`);
  } catch (e) {
    // ignore
  }
}
'
fi

echo ""
echo "### Cargo Dependencies ###"
cargo_file="crates/vectrace-wasm/Cargo.toml"
if [ -f "$cargo_file" ]; then
  grep -E "^[a-zA-Z0-9_-]+ =" "$cargo_file" | while read -r line; do
    dep=$(echo "$line" | cut -d' ' -f1)
    version=$(echo "$line" | cut -d' ' -f3 | tr -d "\"")
    echo "$dep $version"
  done
fi
