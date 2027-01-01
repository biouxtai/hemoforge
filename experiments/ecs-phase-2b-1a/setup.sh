#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
mkdir -p "$1/pkgs"
cp ../ecs-phase-2a/workspace.blood "$1/"
cp -r ../../packages/hemoforge_{core,ecs} client "$1/pkgs/"
if [[ -f references.blood ]]; then
    cp references.blood "$1/pkgs/hemoforge_ecs/"
fi
