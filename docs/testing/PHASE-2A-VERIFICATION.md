# Phase 2A verification · 2026-12-31

## Modular assignment recheck

Same revision and pins as below. At recheck the foundation, modular guides,
loose prompt, ZIP and Phase 2A work were already untracked alongside the
modified README. Baseline verification now passed 20/20 including the orphan
regression. Both release benchmarks ran in a fresh source copy without
stores or output directories to preserve the original CSVs. The only Blood
edit expanded the experimental model from four matching pairs to all 16
ordered pairs. The final release runlab executable matched the measured
binary byte for byte. The results below include the expanded suite.

Checked local Markdown links, root routing, nine instruction modules, four
workflows, assignment and template metadata, and seven package guides against
their Blood manifest names. Corrected the transform backlog target and
roadmap paths. No package moves required. The earlier loose prompt remains
untouched. The commands below ran with cached Cargo dependencies
(`CARGO_NET_OFFLINE=true`). Upstream reported nine manifest lint warnings
and six unused imports. The release oracle and ten selected tests passed.
The production graph still has only hemoforge_core below hemoforge_ecs.
Source hashes for packages, tools, manifests and the lock matched at handoff.

## Original reproduction context

Start HEAD `cc47df1efc17731671327adcc6498d23659536ce4dfb107af1b0bc13057d3cd8`,
main tracking origin/main. HEAD alone contains LICENSE and README.md. The
working tree already contained a modified README, the untracked foundation,
AGENTS.md, assignment, notices and an unrelated WebP. The measured baseline
is that working tree. No commit or staging changes. Before editing, hashes
of existing package, example, benchmark, test and tool files, README, image,
instructions, pin and lock were captured locally. The source, manifest,
README and instruction hashes still match. The unrelated untracked WebP was
present at the first comparison and absent at the final check. No experiment
edited or removed it.
The only addition under packages is `hemoforge_transform/orphan_tests.blood`.
The production graph has no edge into experiments.

Bazzite 45 x86-64, 9800X3D, 123 GiB, Clang 23.1.8, Python 3.15.2,
Anomaly Blood 0.0.29 (#60aab0c7, store vintage #0a10e4f8),
release revision `e81cbcb1b714fe58b5f7105029795fb684385674`.
Official skill and [reference pins](../compatibility/UPSTREAM.md) unchanged.
Rust and Cargo 1.101.0 were used only outside the engine.

## Procedures and outcomes

Start in the repository root after the user-local [setup](../development/BUILD.md).
The first two verification commands below ran before source edits.
The original suite passed 19/19 with no lint findings, and the
[original release benchmark](../../experiments/ecs-phase-2a/results/foundation.txt)
completed. Its two-field workload is separate from Phase 2A.

```sh
export PATH="$HOME/.local/share/hemoforge:$PATH"
bash tools/verify.sh
python3 tools/bench.py release
```

For final verification run

```sh
set -eu
export PATH="$HOME/.local/share/hemoforge:$PATH"
bash tools/verify.sh
blood check
blood lint
BLOOD_NO_VERDICT_CACHE=1 blood test hemoforge_ecs
BLOOD_NO_VERDICT_CACHE=1 blood test --asan
BLOOD_NO_VERDICT_CACHE=1 blood test --ubsan
BLOOD_NO_VERDICT_CACHE=1 blood test --tsan
blood pkg graph
bash tools/reference.sh
env -u DISPLAY -u WAYLAND_DISPLAY out/headless >out/phase2a-demo1
env -u DISPLAY -u WAYLAND_DISPLAY out/headless >out/phase2a-demo2
cmp out/phase2a-demo1 out/phase2a-demo2
d=$(mktemp -d "$PWD/out/phase2a-core.XXXXXX")
mkdir "$d/pkgs"
cp -r packages/hemoforge_{core,ecs} "$d/pkgs/"
cp experiments/ecs-phase-2a/workspace.blood "$d/"
(cd "$d" && blood --frozen check && BLOOD_NO_VERDICT_CACHE=1 blood test)
git diff --check
cd experiments/ecs-phase-2a
bash verify.sh
python3 bench.py
bash bevy-tests.sh
```

| Scope | Observed result |
|---|---|
| Production workspace | Frozen check, ordinary check, lint clean. 20/20 uncached tests including middle deletion. ECS selection 5/5. Fresh core plus ECS workspace 6/6. |
| Foundation sanitizers | ASan, UBSan and TSan each passed 19, skipped the VM-only scoped task test. It passed in the ordinary suite. |
| Headless | Separate release build. Two display-free runs exited zero and compared byte-for-byte. `entities=2 x=8.0 messages=7 ns=60000000`. |
| Experimental workspace | Check, lint clean. 14/14 uncached in ordinary and release modes and 14/14 under each of ASan, UBSan and TSan. No skips. |
| Consumer | Two-plugin build and three-plugin build each passed the consumer test and produced four `joined=12` lines twice, exit zero. Exact patch round trip and hashes passed. |
| Rejections | All 22 expected failures matched the recorded full diagnostics. Passing controls ran separately. |
| Production characterization | Isolated row test reproduced foreign access if the caller reuses a domain. This test deliberately characterizes the existing contract violation. |
| Measurements | Counts and checksums passed across 72 ECS combinations and 8 bounded tree cases. See [benchmark record](PHASE-2A-BENCHMARKS.md). |
| Reference | Existing release oracle passed stale entity and math fixtures. Ten selected upstream Bevy tests passed, 966 filtered. No comprehensive differential equivalence claim. |

`tools/verify.sh` runs `BLOOD_NO_VERDICT_CACHE=1 blood test` and the
standalone release build. The [experiment verifier](../../experiments/ecs-phase-2a/verify.sh)
records the exact commands, copies plugin packages into a temporary workspace,
reverses [third.patch](../../experiments/ecs-phase-2a/third.patch), builds
without eclipse and applies the patch with zero fuzz. It verifies unchanged
engine and earlier plugin hashes, compares all package sources and runs both
executables twice. Requires bash, patch, diff, cmp and GNU coreutils.
The original trial of the harness tried to remove an empty directory that
GNU patch had already removed. The conditional cleanup fixed this harness failure.

## Test oracles and safety coverage

- [Transform regression](../../packages/hemoforge_transform/orphan_tests.blood)
  checks two branches with leaf-before-parent and parent-before-leaf dense
  order. A translated middle ancestor disappears. Direct children detach,
  grandchildren retain their parents, local transforms remain effective.
  Expected columns use hand-calculated quarter turns, nonuniform scales and
  translations, including the surviving matrix diag(15,12,28) with translation
  (−2,6,−1). All four columns are compared with a 2e−5 tolerance.
- [Multi-slot model](../../experiments/ecs-phase-2a/pkgs/lab/model_tests.blood)
  ran `blood test --seeds 0:128 'lab.multi slot differential trace'`.
  Seeds 0–127 × 384 operations × 16 ordered layout pairs = 786,432 state transitions.
  Capacity eight. The oracle retains a permanent record per birth rather than
  implementing generations. It tracks independent optional values, pending
  birth indices, live count and writes. Each step checks acceptance or returned
  values, liveness of all historical handles, both components, filtered sum,
  queue sequence, tick and invariants. These sampled traces supplement the
  original 16,384 exhaustive single-slot traces. No formal proof.
- [Boundary tests](../../experiments/ecs-phase-2a/pkgs/lab/tests.blood)
  exercise identical slot and generation with equal caller domains, new
  issuers, lifetime serial cap, generation retirement at two, tick exhaustion,
  duplicate registrations and invalid capacities. Heap-owned vectors of long
  strings survive growth to 256, swap relocation, read iteration, replacement,
  rejection and removal. [Batches](../../experiments/ecs-phase-2a/pkgs/lab/batch.blood)
  check FIFO, full admission, typed receipts and old-generation rejection.
- [Packed pair probe](../../experiments/ecs-phase-2a/pkgs/lab/pair_tests.blood)
  exercises exclusive access through known disjoint columns with mismatched
  dense positions, relocation, missing and stale targets and a two-write tick
  budget. Its private helper cannot serve as an arbitrary plugin join.
  The final release benchmark binary compared byte-for-byte equal to the
  measured build after adding these test-only controls.
- [Compiler controls](../../experiments/ecs-phase-2a/pkgs/control/checks.blood)
  cover disjoint fields, two distinct mutable worlds, scoped query collection,
  layer wrapping, generated names and arena scratch.
  [Full refusal output](../../experiments/ecs-phase-2a/results/diagnostics.txt)
  maps each filename to the exact diagnostic. The verifier compiles each probe
  alone against the lab, requires nonzero status and diffs the complete log.
  [Limitations](../development/BLOOD-LIMITATIONS.md) distinguishes constraints
  from unresolved compiler behavior.
- Code and expanded `lab.Cell` review found no authored unsafe, pointer,
  unchecked erasure, native callback or FFI escape. The runtime, allocator,
  standard map/vector operations, compiler-generated ownership code, OS,
  sanitizer runtimes and performance counters remain trusted. Sanitizers
  exercise observed executions. TSan on serial code does not validate parallel
  scheduling. No exhaustive leak or arbitrary plugin-code guarantee.

## Upstream test lane

[bevy-tests.sh](../../experiments/ecs-phase-2a/bevy-tests.sh) tests a disposable
git archive outside HemoForge. The first `cargo test -p bevy_ecs --lib --no-default-features --features std`
attempt could not compile upstream unit tests. E0432 and E0425 referred to
reflection imports and FILTER_MESSAGE. Using the pinned crate's default test
features resolved the failure without changing source. Six upstream warnings
remained. The ten passing cases cover concurrent registration, sparse query
filters and removal, sparse change tracking, access conflict, resource init and
command cleanup on application or early drop. Cargo resolves test-only dependencies
in the scratch tree. These can vary on a new machine. The separate existing
release oracle still uses its original reduced feature set.
