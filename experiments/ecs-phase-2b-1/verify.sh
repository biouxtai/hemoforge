#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
d=$(mktemp -d)
trap 'rm -rf "$d"' EXIT
mkdir "$d/pkgs"
cp ../ecs-phase-2a/workspace.blood "$d"
cp -r ../../packages/hemoforge_{core,ecs} consumer "$d/pkgs/"
cd "$d"
export BLOOD_NO_VERDICT_CACHE=1
blood --frozen check
blood lint
blood test identity_client
probe() {
    printf 'namespace identity_client\n%s\n' "$2" >pkgs/consumer/bad.blood
    if blood --format=compact check >log 2>&1; then echo "unexpected success $2"; exit 1; fi
    grep -F "rejected $1:" log | cut -d: -f1
}
probe privacy_violation 'priv fn fake() -> hemoforge_ecs.identity.Issuer { hemoforge_ecs.identity.Issuer { budget: 1, issued: 0 } }'
probe privacy_violation 'priv fn fake() -> hemoforge_ecs.identity.Handle { hemoforge_ecs.identity.Handle { source: std.tasks.CancelSource.new(), slot: 0, generation: 1 } }'
probe not_copyable 'priv fn copy(ids: hemoforge_ecs.identity.Issuer) -> hemoforge_ecs.identity.Issuer { ids.clone() }'
probe not_copyable 'priv fn copy(w: hemoforge_ecs.identity.World) -> hemoforge_ecs.identity.World { w.clone() }'
probe not_copyable 'priv fn copy(h: hemoforge_ecs.identity.Handle) -> hemoforge_ecs.identity.Handle { h.clone() }'
probe aliased_call_arguments 'priv fn pair(mut a: hemoforge_ecs.identity.World, mut b: hemoforge_ecs.identity.World) {}
priv fn bad(mut w: hemoforge_ecs.identity.World) { pair(mut w,mut w) }'
probe live_view 'priv fn escape() -> std.tasks.CancelToken {
    let s = std.tasks.CancelSource.new()
    defer std.tasks.CancelSource.close(move s)
    s.token()
}'
probe sealed_field_read 'priv fn read(h: hemoforge_ecs.identity.Handle) -> u64 { h.slot }'
probe linear_not_consumed 'priv fn lose(move h: hemoforge_ecs.identity.Handle) {}'
probe privacy_violation 'priv fn fake() -> hemoforge_ecs.identity.World { hemoforge_ecs.identity.World { source: std.tasks.CancelSource.new(), label: 0, capacity: 1, last: 1 } }'
rm pkgs/consumer/bad.blood
blood --frozen build identity_client.main --release -o run
stat -c '%s bytes' run
for _ in {1..7}; do /usr/bin/time -f '%M KiB' ./run; done
