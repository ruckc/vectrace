#!/usr/bin/env bash
set -e

# List of workflow files to check
workflows=(".github/workflows/ci.yml" ".github/workflows/deploy.yml")

for workflow in "${workflows[@]}"; do
  if [ -f "$workflow" ]; then
    echo "Checking $workflow"
    # This is a very simple approach: just look for 'uses: ...@...'
    # and try to find the latest version.
    # In a real scenario, we'd use a more robust way.
    grep "uses:" "$workflow" | grep "@" | while read -r line; do
      action=$(echo "$line" | sed -E 's/.*uses: ([^@]+)@.*/\1/')
      current_sha_or_version=$(echo "$line" | sed -E 's/.*@([^ ]+).*/\1/')
      
      # For this task, we'll just report it. 
      # Updating GitHub Actions is tricky without knowing if it's a tag or a SHA.
      # If it's a SHA, we'd need to find the latest commit on that tag.
      # If it's a tag, we'd need to find the latest tag.
      echo "  Found action: $action at $current_sha_or_version"
    done
  fi
done
