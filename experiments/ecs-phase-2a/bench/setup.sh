#!/usr/bin/env bash
set -eu
cd "$(dirname "$0")/.."
root=../..
d=out/base
mkdir -p "$d/pkgs"
cp -r bench/rows bench/trees pkgs/meter "$root"/packages/hemoforge_{ecs,core,math,transform} "$d/pkgs/"
cp workspace.blood "$root/package.lock" "$d/"
