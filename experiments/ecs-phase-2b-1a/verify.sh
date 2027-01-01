#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
d=$(mktemp -d)
trap 'rm -rf "$d"' EXIT
export BLOOD_NO_VERDICT_CACHE=1
bash setup.sh "$d"
cd "$d"
# Characterize the unchanged namespace before installing the additive patch.
mkdir -p clean/pkgs/client
cp workspace.blood clean/
cp -r pkgs/hemoforge_* clean/pkgs/
rm clean/pkgs/hemoforge_ecs/references.blood
cp pkgs/client/{package,baseline_tests}.blood clean/pkgs/client/
(cd clean && blood test recovery)
blood --frozen check
blood lint
blood pkg graph
blood test recovery
blood test --release recovery
blood test --seeds 0:128 'recovery.two world histories'
for flag in --asan --ubsan --tsan; do blood test "$flag" recovery; done
blood --frozen build recovery.main --release -o run
./run direct 100000 1
probe() {
    printf 'namespace recovery\n%s\n' "$2" >pkgs/client/bad.blood
    if blood --format=compact check >log 2>&1; then echo "unexpected success $2"; exit 1; fi
    head -1 log
    grep -Fq "rejected $1:" log || { cat log; exit 1; }
}
probe privacy_violation 'priv fn fake(move h: hemoforge_ecs.identity.Handle, move s: Shared<u64>) -> hemoforge_ecs.identity.Reference {
    hemoforge_ecs.identity.Reference { target: move h, permit: move s }
}'
probe sealed_field_read 'priv fn forge(r: hemoforge_ecs.identity.Reference) -> Shared<u64> { r.permit.share() }'
probe not_copyable 'priv fn copy(r: hemoforge_ecs.identity.Reference) -> hemoforge_ecs.identity.Reference { r.clone() }'
probe aliased_call_arguments 'priv fn pair(mut a: hemoforge_ecs.identity.Pool, mut b: hemoforge_ecs.identity.Pool) {}
priv fn alias(mut p: hemoforge_ecs.identity.Pool) { pair(mut p,mut p) }'
probe linear_not_consumed 'priv fn lose(move r: hemoforge_ecs.identity.Reference) {}'
probe view_escapes 'priv fn escape(move r: hemoforge_ecs.identity.Reference) -> view hemoforge_ecs.identity.Reference {
    defer hemoforge_ecs.identity.drop_ref(move r)
    r
}'
