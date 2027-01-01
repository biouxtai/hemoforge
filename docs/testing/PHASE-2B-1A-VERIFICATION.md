# Phase 2B.1a · Recovery verification

## Scope and baseline

Starting revision cc47df1efc17731671327adcc6498d23659536ce4dfb107af1b0bc13057d3cd8.
The working copy already contained a modified README, untracked engine,
user-updated AGENTS.md, the extracted 2B.1a assignment and prior research.
The earlier input ZIP was absent at this subphase start. The prompt matched
the earlier archive and needed indexing. The checkpoint, status and ADRs
agreed on Phase 2B.1 review, ADR 0001 active and 0003/0004 proposed.
No existing Phase 2B.1a implementation was present. Compared a pre-edit
snapshot including untracked sources against the handoff. No package, pin,
dependency, production consumer or older measurement changes.

Use the [pinned setup](../development/BUILD.md). Bazzite Linux x86-64,
Ryzen 7 9800X3D, Blood 0.0.29 (#60aab0c7, store #0a10e4f8). Official
Anomaly release skill, compiler help and ownership guide checked. Discovery
included blood pkg search identity (no match), blood map --sig for identity,
linear Vec and perf, blood show for World.spawn, CancelSource.share and
token, CancelToken, CANCEL_SOURCE_MAX_REFS, Shared.strong_count and
Vec.replace. Pinned Bevy checkout a0577b5c6a7b208719dd761c5c6a7a539e472a97.
Cargo dependencies were cached. No compiler or package upgrade.

## Reproduce

Use a disposable copy including untracked files. Run the final two commands
from the repository root or the copy. They create fresh temporary workspaces
themselves. In an extracted review tree omit the Git copy and use a disposable
copy of the extracted files. Preserve all earlier result files before running
the older benchmark drivers.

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
bash experiments/ecs-phase-2b-1a/verify.sh
python3 experiments/ecs-phase-2b-1a/bench.py >results.csv
```

## Results

- [Verifier](../../experiments/ecs-phase-2b-1a/verify.sh) ran the two
  characterizations in an unextended core/ECS workspace. Both passed.
  The disposable overlay then passed frozen check, lint with zero findings,
  graph and 11/11 consumer tests in each of ordinary, release, ASan, UBSan
  and TSan. Zero skips in this consumer. The architecture example also
  passed when appended to scenarios.blood in a separate scratch workspace
  and run with `blood test -k 'recover after loss'`.
- Six compact compiler refusals matched. Fake construction produced
  privacy_violation, permit access sealed_field_read, clone not_copyable,
  mutable alias aliased_call_arguments, lost reference linear_not_consumed
  and escaped borrow view_escapes. The initial escape expectation live_view
  was corrected to the actual diagnostic. The positive view consumer
  reads before releasing. [Limitations](../development/BLOOD-LIMITATIONS.md)
  records the initial span ownership and release helper build failures.
- Foundation frozen and ordinary checks, lint, graph and 28/28 tests passed.
  ECS selection 13/13 and isolated core/ECS 14/14. Native release ran 27/27.
  ASan, UBSan and TSan each passed 27 and skipped the VM-only scoped task
  test. Its separate VM run passed. Two display-free release replays exited
  zero and matched `entities=2 x=8.0 messages=7 ns=60000000` byte for byte.
- Phase 2B.1 passed 128 history seeds, both consumer controls, ten refusals
  and the seven-run harness. Phase 2A passed all 14 tests in ordinary,
  release and each sanitizer, all 128 multi-slot seeds, 22 diagnostics,
  equal-domain characterization and both plugin replays. The release oracle
  and ten Bevy tests passed, 966 filtered. Upstream manifest and unused
  import warnings remained. Both prior benchmark drivers completed in the
  scratch tree. All 864 Phase 2A keys and results matched the original CSV.
- The experiment graph is recovery → hemoforge_ecs → hemoforge_core.
  The production graph contains no experiment edge. No authored unsafe,
  pointer manipulation, FFI, new native dependency or production queue.
  Sanitizer observations cover these serial runs only.

## Model

[Independent histories](../../experiments/ecs-phase-2b-1a/client/model_tests.blood)
use integer birth IDs, a count of births since reset, an active ID and a
queued ID. The only engine references belong to the modeled consumer and
command. No extra oracle handle survives release. After every action both
worlds check len, full live enumeration, outstanding counts, all held and
queued reads, stale outcomes and foreign rejection. Each capacity-one
world retires after two births. Shutdown closes the world before releasing
surviving references. Fresh worlds have identical labels.

The nine actions are insert, recover, release, enqueue, cancel, commit,
foreign commit, destructive scan and shutdown/recreate. Inapplicable
actions count as no-ops. All 9^4 traces on the first world with a second
foreign destination × four steps × two modes give 52,488 transitions.
`blood test --seeds 0:128 'recovery.two world histories'` selects either world
at each of 256 steps × 128 seeds × two modes, another 65,536 transitions.
No mismatch in 118,024 total. Separate tests exercise two-slot loss, sparse
five-slot traversal, saturation, invalid limits, retry, duplicate work and
late cancellation. This does not exhaust larger state spaces.

## Release timings

[Driver](../../experiments/ecs-phase-2b-1a/bench.py) uses a frozen default
release build and five fresh processes per configuration, alternating
mode order. No CPU isolation. Each timing cell is **median, minimum,
maximum** in ms for the whole stage. RSS is GNU time process peak in KiB,
median (range). Zero-entity rows time 10,000 fresh issuer/world creations
with vector insertion and issuer finish, excluding world teardown. Other
rows use one world. Direct 100k shutdown below 0.001 ms is shown in ns below.

| Mode | Entities | Refs each | RSS KiB | Create or insert | Recover | Validate | Cancel | Release | Scan | Churn | Shutdown |
|---|---:|---:|---:|---|---|---|---|---|---|---|---|
| directory | 0 | 0 | 7088 (6860–7092) | 0.807 0.703 1.008 | — | — | — | — | — | — | — |
| direct | 0 | 0 | 7084 (6808–7108) | 0.799 0.661 0.833 | — | — | — | — | — | — | — |
| directory | 100000 | 1 | 12104 (12004–12384) | 1.889 1.707 2.225 | 2.619 2.611 2.674 | 0.088 0.084 0.093 | 1.741 1.738 1.742 | 0.911 0.896 0.944 | 0.041 0.035 0.042 | 1.935 1.921 1.973 | 0.458 0.454 0.460 |
| direct | 100000 | 1 | 8688 (8568–8776) | 1.497 1.295 1.507 | 2.959 2.882 3.047 | 0.094 0.088 0.134 | 1.730 1.728 1.741 | 0.896 0.895 0.906 | 0.038 0.035 0.048 | 1.864 1.857 1.880 | <0.001 |
| directory | 100000 | 3 | 21640 (21564–21716) | 1.587 1.489 1.684 | 5.347 5.155 5.570 | 0.327 0.268 0.468 | 1.754 1.744 1.802 | 2.686 2.685 2.697 | 0.037 0.037 0.041 | 1.931 1.924 1.939 | 0.457 0.455 0.458 |
| direct | 100000 | 3 | 15048 (14636–15192) | 1.327 1.306 1.367 | 5.169 5.130 5.233 | 0.270 0.267 0.286 | 1.755 1.738 1.771 | 2.693 2.686 2.800 | 0.038 0.037 0.041 | 1.861 1.856 1.967 | <0.001 |
| directory | 1000000 | 1 | 120492 (120160–120580) | 18.148 17.542 19.191 | 31.090 30.857 31.328 | 1.578 1.285 2.020 | 17.447 17.416 17.964 | 8.963 8.956 9.006 | 0.623 0.496 0.810 | 19.391 19.329 19.474 | 6.975 6.674 7.710 |
| direct | 1000000 | 1 | 64844 (64548–64916) | 13.824 13.287 14.070 | 30.075 29.645 30.752 | 1.575 1.465 1.757 | 17.457 17.283 17.507 | 8.978 8.954 9.490 | 0.632 0.418 0.671 | 18.650 18.581 19.713 | 2.415 2.190 3.068 |
| directory | 1000000 | 3 | 215792 (215684–215892) | 19.085 18.642 21.691 | 60.400 59.956 62.054 | 4.213 3.712 4.652 | 17.609 17.573 17.657 | 30.030 29.909 31.222 | 0.597 0.485 0.627 | 19.362 19.293 19.947 | 6.966 6.862 7.221 |
| direct | 1000000 | 3 | 160068 (159924–160184) | 14.014 13.720 14.856 | 60.389 59.709 64.342 | 4.372 3.768 4.566 | 17.479 17.418 17.855 | 30.368 29.806 32.488 | 0.702 0.623 0.897 | 18.636 18.611 19.683 | 2.785 2.147 4.171 |

Direct 100k shutdown took 381 (350–411) ns with one reference per birth
and 351 (311–421) ns with three, near timer noise. These are teardown
calls after external release. Process RSS includes the executable, runtime,
world and growing vectors. It cannot establish a per-reference memory cost.

The [workload](../../experiments/ecs-phase-2b-1a/client/main.blood)
inserts tags 1 through N, recovers each birth, retains K copies and releases
the temporary. The quota is NK + 1. It validates all NK, then retains,
reads and cancels one extra command per birth, drops all external references,
scans tags and removes/reinserts each birth once. Python checks emitted
results independently of assertions. For T = N(N+1)/2 the expected stage
values are N, NK, KT, T+NK, 0, T, T+N and final live count N. All 330
stage rows across 50 processes matched. Raw rows are in the review ZIP.

The compiler reports 32 bytes per Reference and 32 per optional canonical
Handle on this target. Span allocation counts and cumulative heap bytes
include growth and differ from resident or retained memory.

| Stage | 100k allocations / bytes | 1M allocations / bytes |
|---|---:|---:|
| Directory insert | 48 / 14,680,248 | 57 / 117,440,768 |
| Direct insert | 32 / 6,291,640 | 38 / 50,331,880 |
| Recover one, either mode | 16 / 8,388,608 | 19 / 67,108,888 |
| Recover three, either mode | 18 / 33,554,448 | 21 / 268,435,496 |
| Churn | 1 / 64 | 1 / 64 |

Creation reported 20,013 allocations and 7,643,240 bytes per 10,000.
The remaining stages reported zero allocations. Hardware counters, actual
allocator overhead per object, concurrent behavior and cross-platform
performance were unmeasured. The two paths share test tags and experiment
scaffolding. These are lifecycle measurements only.
