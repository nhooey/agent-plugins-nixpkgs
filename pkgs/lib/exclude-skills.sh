#!/usr/bin/env bash
set -euo pipefail

for name in "$@"; do
  if [ ! -e "skills/$name" ]; then
    echo "excludeSkills: skill '$name' not found under skills/" >&2
    exit 1
  fi
  rm -r "skills/$name"
done
