#!/usr/bin/env bash
set -eu
cd "$(dirname "$0")"
mkdir -p out
dir=$(mktemp -d "$PWD/out/check.XXXXXX")
trap 'rm -rf "$dir"' EXIT
cp -r pkgs/lab "$dir/"
mkdir "$dir/reject"
echo 'Workspace { members: ["lab","reject"], toolchain: "0.0.29" }' >"$dir/workspace.blood"
echo 'Package { name: "reject", version: "0.1.0", deps: [Dep { name: "lab" }] }' >"$dir/reject/package.blood"
for path in probes/*.blood; do
    cp "$path" "$dir/reject/lib.blood"
    echo "=== $path"
    if (cd "$dir"; blood --no-color check) >"$dir/diag" 2>&1; then echo "unexpected success"; exit 1; fi
    cat "$dir/diag"
done
