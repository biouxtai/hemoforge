#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
[[ $(blood --version) == "blood 0.0.29 ("* ]]
mkdir -p out
export BLOOD_NO_VERDICT_CACHE=1
blood --frozen check
blood lint
blood test
blood test --release
blood test --seeds 0:128 'lab.multi slot differential trace'
blood test --asan
blood test --ubsan
blood test --tsan
blood show --expanded lab.Cell >out/generated.blood.txt
grep -q 'struct SoA' out/generated.blood.txt
if grep -En 'std\.Unsafe|@export|extern service|MutPtr|\bPtr\b' out/generated.blood.txt; then exit 1; fi
bash probes.sh >out/observed.txt
diff -u results/diagnostics.txt out/observed.txt
printf '%s\n' 'All expected compiler diagnostics matched.'
bash bench/setup.sh
(cd out/base && blood --frozen check && blood lint && blood test rows)
dir=$(mktemp -d "$PWD/out/integration.XXXXXX")
trap 'rm -rf "$dir"' EXIT
cp -r workspace.blood pkgs "$dir/"
(
    cd "$dir"
    patch --batch --fuzz=0 -R -p1 <../../third.patch
    if [[ -d pkgs/eclipse ]]; then rmdir pkgs/eclipse; fi
    find pkgs -type f ! -path 'pkgs/consumer/*' -print0 | sort -z | xargs -0 sha256sum >before
    for stage in two three; do
        if [[ "$stage" == three ]]; then
            patch --batch --fuzz=0 -p1 <../../third.patch
            sha256sum -c --quiet before
            diff -ru ../../pkgs pkgs
        fi
        blood --frozen check
        blood test consumer
        blood --frozen build consumer.main --release -o "$stage"
        for run in 1 2; do
            env -u DISPLAY -u WAYLAND_DISPLAY "./$stage" >"$stage.$run"
        done
        cmp "$stage.1" "$stage.2"
        printf 'joined=12\n%.0s' {1..4} | cmp - "$stage.1"
    done
    cmp two.1 three.1
    cat three.1
)
