#!/usr/bin/env bash
set -euo pipefail
[[ $(blood --version) == "blood 0.0.29 ("* ]]
blood --frozen check
blood lint
BLOOD_NO_VERDICT_CACHE=1 blood test
mkdir -p out
blood --frozen build headless.main --release -o out/headless
for i in 1 2; do
    env -u DISPLAY -u WAYLAND_DISPLAY ./out/headless >"out/replay$i"
done
cmp out/replay1 out/replay2
printf 'entities=2 x=8.0 messages=7 ns=60000000\n' | cmp - out/replay1
cat out/replay1
