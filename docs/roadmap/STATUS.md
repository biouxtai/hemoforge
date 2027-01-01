# HemoForge status • 2026-12-31

## Phase 2B.1a • ready for reference API review

The [isolated prototypes](../architecture/ECS-ENTITY-REFERENCES.md)
recover births after last-reference loss. Both passed [verification](../testing/PHASE-2B-1A-VERIFICATION.md)
including 118,024 model transitions and six downstream refusals.
[ADR 0005](../decisions/0005-reference-recovery.md) proposes direct
reacquisition with checked permits and owner cleanup at saturation.
Review quota, cursor behavior and explicit release before adoption.
Run `bash experiments/ecs-phase-2b-1a/verify.sh` with the pinned setup.

No production API or dependency changed. The original opt-in identity path
still strands a live birth after its last handle is released. ADR 0001 remains
active. ADRs 0003 and 0004 remain proposed. No adoption or Phase 2B.2 approval.

## Phase 2B.1 • identity API review snapshot

The authorized [opt-in lifecycle](../architecture/ECS-IDENTITY-LIFECYCLE.md)
uses a retained Blood owner for each handle. Arbitrary repeated world labels
are safe on this path. Legacy callers still need unique domains.
[ADR 0004](../decisions/0004-live-world-identity.md) proposes this ownership
contract. ADR 0003 is supported for investigation and remains proposed.
ADR 0001 continues to govern existing storage. No consumers were migrated.

[Verification and timings](../testing/PHASE-2B-1-VERIFICATION.md) cover 28
workspace tests, 40,960 model transitions, ten downstream refusals, sanitizer
runs and the unchanged Phase 2A characterization. Run `bash tools/verify.sh`
then `bash experiments/ecs-phase-2b-1/verify.sh` with the pinned setup.

Review explicit handle release, issuer shutdown and the pinned token equality
assumption. App ownership, component registration, storage changes and Phase
2B.2 remain outside this approval.

## Phase 2A • historical review snapshot

[ADR 0001](../decisions/0001-storage.md) still governs production.
[ADR 0003](../decisions/0003-typed-composition.md) is proposed only.
`World<R,S>`, the app, the facade, production transforms and all dependencies
are unchanged. The only new file under packages is the middle-ancestor
deletion regression. AGENTS.md was reviewed and left in force.

- [Assessment and Phase 2B plan](../architecture/ECS-STORAGE-ASSESSMENT.md).
  Four safe Blood layouts and mixed placements passed the independent plugin
  fixture. Adding a third plugin required only its package and consumer wiring.
  Composition is static. Public position-dependent bindings need further work.
- [Verification](../testing/PHASE-2A-VERIFICATION.md). Foundation 20/20,
  ECS 5/5, experiments 14/14. ASan, UBSan and TSan each passed 19 foundation
  tests with one VM-only skip and all 14 experiment tests. The model exercised
  786,432 transitions across all 16 ordered layout pairs. All 22 negative compiler probes matched. The reference
  fixtures and two standalone display-free replays passed.
- [Measurements](../testing/PHASE-2A-BENCHMARKS.md). For 1M entities the
  packed-plus-keyed prototype favors sparse joins. Rows retain advantages
  for dense joins, churn and destruction. The 2,048-node chain took 62.819 ms
  versus 0.084 ms for the star. Retain the [traversal backlog](ROADMAP.md).
- Production still relies on caller-unique domains. A characterization test
  reproduced foreign access with reused domains. The experiment checks owner
  and generation, subject to a scoped issuer and runtime root ID wrap limit.
  App ownership, barriers, change history and mutable resources remain open.

The modular assignment was revalidated against the existing Phase 2A work.
All seven package guides match their manifests. The [repeat measurement](../testing/PHASE-2A-BENCHMARKS.md#repeat-measurement)
confirmed the join tradeoff. The full sparse workload used less peak memory
with packed and keyed stores but took slightly longer than rows.

## Foundation history before Phase 2A

Milestones 0–8 have a working headless path. This is an experimental API.
The original checkout contained README.md with uncommitted licensing edits and
an Apache LICENSE. Both decisions remain intact. Current AGENTS.md contains
the project instructions. No release or push has been made.

- Toolchain, skill and reference are pinned in [setup](../development/BUILD.md)
  and [upstream](../compatibility/UPSTREAM.md). No system package changes.
- ADR 0001 selects explicit typed rows, generational SlotMap storage and
  serial callbacks. ADR 0002 selects first-party pure Blood math. The graph
  is acyclic. All seven libraries, probe, example and benchmark compile.
- A clean source copy without the workspace store passed dependency fetch,
  frozen check, lint with zero findings, all 19 uncached tests and two identical
  release runs with display variables removed. The user package cache was
  available. A separate core plus ECS workspace passed all six tests.
- ASan and UBSan each passed 18 tests. Both skipped the VM-only scoped task
  test, which passed in the standard suite. The bounded lifecycle model
  covers 16,384 traces. The isolated Rust oracle passed representative math
  and entity fixtures. [Benchmarks](../testing/BENCHMARKS.md) cover 1k–1M.
- No observed failing test. Known constraints include caller-managed domain
  uniqueness, a closed row schema, coarse change tracking, infallible serial
  systems, one consumer per message batch, mandatory pose on Node, and a
  propagation barrier for parent deletion. Blood 0.0.29 has a reproducible
  generic callback borrow limitation. No memory-safety proof or comprehensive
  Bevy parity claim. No project-authored unsafe or FFI was found.
