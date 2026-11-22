#!/bin/sh
set -eu

profile_name=default.code-profile

script_dir=$(CDPATH= cd "$(dirname "$0")" && pwd)
repo_dir=$(CDPATH= cd "$script_dir/.." && pwd)
source_file="$HOME/Downloads/$profile_name"
destination_dir="$repo_dir/vscode-profiles"

if [ ! -f "$source_file" ]; then
  echo "Error: profile not found: $source_file" >&2
  exit 1
fi

mkdir -p "$destination_dir"
cp -p "$source_file" "$destination_dir/$profile_name"
printf 'Copied %s to %s\n' "$source_file" "$destination_dir/$profile_name"
