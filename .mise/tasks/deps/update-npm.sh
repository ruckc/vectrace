#!/usr/bin/env bash
set -e

# Use npm outdated to find updates
outdated_json=$(npm outdated --json || true)

if [ -z "$outdated_json" ] || [ "$outdated_json" = "{}" ]; then
  echo "No updates found."
  exit 0
fi

# We will use node to process the JSON
echo "$outdated_json" | node -e '
const fs = require("fs");
const { execSync } = require("child_process");

try {
  const outdated = JSON.parse(fs.readFileSync(0, "utf8"));
  const pkg = JSON.parse(fs.readFileSync("package.json", "utf8"));

  const updates = [];
  const majors_skipped = [];

  for (const name in outdated) {
    const info = outdated[name];
    const current = info.current;
    const wanted = info.wanted;
    const latest = info.latest;

    if (!current) {
        const range = (pkg.dependencies && pkg.dependencies[name]) || (pkg.devDependencies && pkg.devDependencies[name]);
        if (!range) continue;
        
        if (wanted && wanted !== range) {
             updates.push({
                package: name,
                old: "unknown",
                new: wanted,
                type: "update"
             });
        }
        continue;
    }

    const currentMajor = current.split(".")[0];
    const latestMajor = latest.split(".")[0];

    if (currentMajor !== latestMajor) {
      majors_skipped.push(`${name} ${current} -> ${latest}`);
    } else if (wanted !== current) {
      updates.push({
        package: name,
        old: current,
        new: wanted,
        type: "update"
      });
    }
  }

  // Now apply the updates
  for (const update of updates) {
    console.log(`UPDATING: ${update.package} ${update.old} -> ${update.new}`);
    try {
      execSync(`npm install ${update.package}@${update.new} --package-lock-only --ignore-scripts`, { stdio: "inherit" });
    } catch (e) {
      console.error(`Failed to update ${update.package}`);
    }
  }

  // Print results for the caller
  console.log("---RESULTS---");
  console.log(JSON.stringify({ updates, majors_skipped }));
} catch (err) {
  console.error(err);
  process.exit(1);
}
'
