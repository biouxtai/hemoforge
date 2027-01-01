# Phase 2B.1 · Verification and measurements

## Baseline and reproduction

HEAD cc47df1efc17731671327adcc6498d23659536ce4dfb107af1b0bc13057d3cd8
contains only the original license and README. The modified README,
untracked engine, historical prompt, Phase 2A records and new assignment
were present at intake. The project checkpoint agreed with the checkout
on ADR 0001, proposed ADR 0003 and the unresolved issuer boundary. The
new assignment authorizes only the parallel identity API. The phase prompt
and identity guide already existed but lacked index and ECS routing.

Bazzite x86-64, Ryzen 7 9800X3D, Blood 0.0.29 (#60aab0c7, store
#0a10e4f8). See [pins](../compatibility/UPSTREAM.md) and
[setup](../development/BUILD.md). The official release skill retains its
older example label. No pin changed. Cargo dependencies were cached.

Run in disposable copies to keep original measurements and the working
tree intact. Repeat the copy for each pass from the repository root.

```sh
export PATH="$HOME/.local/share/hemoforge:$PATH"
export BLOOD_NO_VERDICT_CACHE=1 CARGO_NET_OFFLINE=true
d=$(mktemp -d)
git ls-files -co --exclude-standard -z | tar cf - --null -T - | tar xf - -C "$d"
cd "$d"
set -ex
blood pkg fetch
bash tools/verify.sh
blood check
blood lint
blood pkg graph
blood test hemoforge_ecs
blood test --seeds 0:128 'hemoforge_ecs.identity.birth history traces'
blood test --release headless hemoforge hemoforge_app hemoforge_core hemoforge_ecs hemoforge_math hemoforge_time hemoforge_transform 'probe.dense relocation and disjoint fields'
blood test --engine vm -k 'scoped deterministic'
blood test --asan
blood test --ubsan
blood test --tsan
mkdir -p out/core/pkgs
cp -r packages/hemoforge_{core,ecs} out/core/pkgs/
cp experiments/ecs-phase-2a/workspace.blood out/core/
(cd out/core && blood --frozen check && blood test)
bash experiments/ecs-phase-2b-1/verify.sh
bash tools/reference.sh
bash experiments/ecs-phase-2a/verify.sh
bash experiments/ecs-phase-2a/bevy-tests.sh
python3 tools/bench.py release
python3 experiments/ecs-phase-2a/bench.py
```

The baseline ran fetch, tools/verify.sh, graph, foundation benchmark,
reference, Phase 2A verification and upstream tests, three sanitizer modes
and release/VM selections. Baseline check and lint passed, 20/20 ordinary.
Unfiltered `blood test --release` exited 2 after 19 passes and one refusal
for probe.scoped deterministic tasks (VM fibers). The explicit release
selection above passed 19/19 and the separate VM run passed. Each sanitizer
passed 19 with that one skip. Forcing the standalone source-equality control
with `blood test --engine vm -k 'live token'` in a scratch probe was refused
because host effects require native execution. Native ordinary and release
controls passed. The initial consumer probes also used `blood --json check`.
The retained harness checks diagnostic names in compact output.

## Final results

- Frozen and ordinary check passed. Zero lint findings. Workspace 28/28,
  ECS 13/13, isolated core plus ECS 14/14. Native release 27/27 with the
  VM case separately passing. ASan, UBSan and TSan each passed 27, skipped
  the same VM case and had no failures. These serial runs cannot establish
  parallel safety or prove absence of leaks.
- Both baseline and final demo pairs exited zero without DISPLAY or
  WAYLAND_DISPLAY and matched byte for byte including the expected newline.
  Each printed `entities=2 x=8.0 messages=7 ns=60000000`.
- [Downstream harness](../../experiments/ecs-phase-2b-1/verify.sh) passed
  two controls and checked ten failures. Issuer, World and Handle literals
  produced privacy_violation and each clone produced not_copyable. Aliased
  mutation gave aliased_call_arguments, escaping token live_view, private
  slot sealed_field_read and discarded handle linear_not_consumed.
- Phase 2A ordinary, release and three sanitizer modes passed 14/14 each.
  The 786,432-transition suite, all 22 diagnostic comparisons and the
  two/three plugin patch round trip with repeated joined=12 output passed.
  The [unchanged row fixture](../../experiments/ecs-phase-2a/bench/rows/domain_tests.blood)
  reproduced foreign reads. Equal domains and matching SlotMap words create
  indistinguishable legacy entities. The downstream identity test instead
  receives Foreign and validates both original owners.
- Reference oracle passed. Ten selected Bevy tests passed with 966 filtered,
  nine upstream manifest warnings and six unused imports. Both existing
  benchmark drivers completed in scratch. All 864 Phase 2A operation keys
  and results matched the original CSV. Original measurements remain intact.
- Validated 141 relative Markdown links, ten instruction modules, four workflows,
  both assignment headers, the template and seven package guides against manifests.
- Reviewed AGENTS.md, graph, source differences including untracked files
  and `git diff --check`. Only core is below ECS. The consumer workspace
  depends directly on ECS and production has no experiment edge. No new
  package dependency, authored unsafe operation, raw pointer or FFI.

## Model and boundaries

[Birth history](../../packages/hemoforge_ecs/identity_tests.blood) retains
every handle. Each independent model birth records side, liveness and a
remaining reuse allowance. Available predecessor birth indices follow LIFO.
The oracle never reads a handle's slot or generation. After every operation
both worlds validate every historical handle. Checks cover exact faults,
live, free, allocated and spent counts and distinct in-bounds reusable slots.

Seeds 0–127 × 128 operations = 16,384 transitions, capacity four per
world, generation limit two. A separate exhaustive pass covers all 4^6
six-action traces, spawn or remove latest on either side, capacity one,
limit two, for 24,576 transitions. Zero mismatches. Separate cases cover
the final u64 issuance via private test state, terminal failure, retirement,
deferred stale and foreign commits, owned cancellation before and after
shutdown, same-label recreation and skipped zero in a two-bit label stream.
The [invariant](../architecture/ECS-IDENTITY-LIFECYCLE.md) relies on live
owner equality independently of this finite sample.

## Release measurements

Seven separate default release runs of identity_client.main, 100,000
operations per stage, same inputs and checks. Each issues empty worlds,
then uses a separate bounded world for two generations of entities. Timings
include vector growth for owned results. Foreign checks use another owner,
stale checks use the original births after reuse. Final cleanup closes the
populated world and releases 200,000 handles, then closes the empty worlds.
Times are nanoseconds per stage from std.perf.now_ns.

| Stage | Median | Min | Max |
|---|---:|---:|---:|
| Issue | 4,788,259 | 3,979,399 | 5,596,148 |
| Spawn | 1,371,345 | 1,294,149 | 1,612,591 |
| Validate | 72,617 | 71,114 | 82,245 |
| Reject foreign | 30,798 | 30,378 | 31,439 |
| Despawn | 117,131 | 113,384 | 121,840 |
| Reuse | 990,464 | 978,321 | 1,047,913 |
| Reject stale | 67,758 | 64,552 | 70,062 |
| Close and release | 911,524 | 908,158 | 915,201 |
| Close empty worlds | 927,395 | 900,865 | 982,499 |

GNU time peak process RSS median 41,716 KiB
(range 41,644–41,792). Release executable 158896 bytes.
RSS includes runtime, vectors and all live sources. Allocation counts,
cache misses and per-stage memory were unmeasured for this fixture.
No CPU isolation or populated-storage speedup claim.
