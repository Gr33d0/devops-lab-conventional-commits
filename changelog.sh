#!/usr/bin/env bash
# Prints Markdown release notes for the commits since the last tag.
# This script is READY. Run it with ./changelog.sh. In Part 3 you add one line to it, near the end.
# Usage: ./changelog.sh [path to a repository]     (default: sandbox/clippy)
set -euo pipefail
repo="${1:-$(dirname "$0")/sandbox/clippy}"

# The last tag, and the subject line of every commit after it (one per line).
last=$(git -C "$repo" describe --tags --abbrev=0)
log=$(git -C "$repo" log "$last"..HEAD --format='%s')

# section TITLE REGEX: prints the commits whose subject matches REGEX as a list under "### TITLE",
# without the "type(scope): " prefix. A section with no matching commit is not printed at all.
section() {
  local lines
  lines=$(grep -E "$2" <<< "$log" | sed -E 's/^[a-z]+(\([a-z0-9-]+\))?!?: //' || true)
  if [ -n "$lines" ]; then
    echo "### $1"
    sed 's/^/- /' <<< "$lines"
    echo
  fi
}

echo "## Changes since $last"
echo

# Any type with a ! right before the colon, like  feat(stats)!: rename fields
section "BREAKING CHANGES" '^[a-z]+(\([a-z0-9-]+\))?!: '
# feat, an optional scope, then ": "   (no !, so a breaking feature is not listed twice)
section "Features" '^feat(\([a-z0-9-]+\))?: '
# fix, an optional scope, then ": "
section "Bug Fixes" '^fix(\([a-z0-9-]+\))?: '

# Part 3, "Copy one line": add your Documentation line right below this comment.

section "Documentation" '^docs(\([a-z0-9-]+\))?: '

# Commits that match none of the regexes above (chore, wip, fix stuff...) are left out.

