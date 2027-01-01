---
project: HemoForge
phase: "02B.1a"
title: "Entity references and live-entity recovery"
type: research
instructions: [architecture, blood, safety, ecs, ecs-identity, testing, performance, bevy-porting, licensing, documentation]
workflows: [research, implementation, verification, checkpoint]
packages: [hemoforge_ecs]
production_changes: false
approval_required_for_migration: true
---

# Phase 2B.1a — Entity references and live-entity recovery

When explicitly assigned, implement and compare safe, runnable alternatives in
experiments/ecs-phase-2b-1a. Leave production code and existing public APIs
unchanged. Tests and documentation are in scope. Stop for review before adoption.
Keep ADR 0001 in force and respect the actual status of ADRs 0003 and 0004.

## Reconcile and reproduce

Follow root and package guidance. Check the working tree including untracked
files, STATUS, ADRs, Mega Mind, the pinned toolchain, official Blood skill and
Phase 2B.1 evidence. Use the required Blood discovery commands. Inspect the
pinned Bevy entity lookup and iteration contracts. Preserve local edits and
previous measurements. Index this assignment in docs/ai/README.md.

Recheck identity.blood, identity_tests.blood and the Phase 2B.1 consumer and
verification script. Establish a downstream baseline using only public APIs.

1. In a capacity-one world with at least two generations, spawn and release the
   only handle. Assert len remains one and another spawn reports Full.
2. Reproduce the two-slot test using a test-only pending command. Move one
   target into a command rejected by a foreign world. Cancel a second command.
   Both cleanups release their targets. Verify the original world has two live
   entities and no capacity. Explain the available public recovery operations.
3. Preserve these as characterizations of the existing contract. The command
   harness is test-only. Do not report an allocator leak or a production queue bug.

## Design and implement

Keep the world responsible for entity lifetime. Dropping a reference or canceling
a command must never silently despawn a live entity. Every live entity must remain
discoverable and removable by an authorized world owner, even when no external
reference survives. Provide a safe public traversal or equivalent recovery path.
Demonstrate removal after traversal without invalidating a borrow. Do not expose
raw slots, unchecked reconstruction or unscoped slot-generation pairs.

Prototype two alternatives if feasible. First investigate a world-owned directory
of canonical linear handles with independently usable validated references.
Second investigate bounded retained references with world-mediated reacquisition.
Other Blood-native designs are welcome. Keep experiments isolated. Use the existing
opt-in module where possible. If private access is essential, use a disposable
copy with a reproducible patch and a downstream consumer. Record compiler blockers
and runnable reduced probes for any design that cannot be completed.

Preserve live-owner isolation, stale-generation rejection, slot retirement and
explicit ownership. Recheck the pinned CancelSource and token contracts. Do not
add unrestricted share or clone. The old bound counts one share per birth.
Derive a new worst-case bound for all surviving shares, including stale generations,
closed worlds, queued work and temporary shares. Enforce limits before acquiring
shares. Test tiny limits, typed rejection, recovery after release and cleanup.
Ensure a saturated reference budget cannot prevent owner cleanup. Numeric identity
alone, labels, caller uniqueness and probabilistic collisions are unacceptable.
Use only safe Blood. No FFI, unsafe operations, new dependencies or pin changes.

## Acceptance gates

- Repeat both baseline scenarios. Discover all surviving births via public APIs,
  remove them, reuse capacity and verify that historical references remain stale.
  Separately test retirement at the last generation.
- Demonstrate camera, targeting and deferred-command consumers referencing the
  same entity across frames. Release or cancel in different orders. Preserve
  other consumers. Verify successful despawn invalidates all remaining references.
  Test foreign commit, retry or recovery, duplicate commands and late cancellation.
- Test equal labels, slots and generations across simultaneous and recreated worlds,
  issuer shutdown, world close with outstanding references and cleanup afterward.
  Prove that references cannot act on replacements. Keep identity distinct from
  persistent IDs and lifecycle authority.
- Extend the independent birth-history model with reference ownership, release of
  the last reference, reacquisition, enumeration, cancel, commit and shutdown.
  Keep logical birth IDs in the oracle without secretly retaining engine handles.
  Check live membership, discoverability, counts and cleanup after each step.
  Run exhaustive small traces and seeded multi-world sequences. Record coverage.
- Use downstream positive controls and negative probes for fabrication, aliasing,
  escaped borrows and linear cleanup. Match intended diagnostics. Check release
  benchmark work with observable counts and checksums independent of assertions.
- Measure separate world creation and per-entity costs. Compare one world with
  100k entities and, where practical, 1M, using one and multiple references per
  entity. Include validation, release, recovery scans, cancellation, churn and
  shutdown. Report allocation counts, memory, handle sizes and time where
  measurable. Keep process RSS separate from per-handle costs. Record repetitions,
  variability, limits and any unavailable metrics.

## Verify and hand off

Follow CONTRIBUTING.md and Phase 2B.1 reproduction instructions in disposable
copies including untracked sources. Run focused checks, lint, ordinary and release
tests, supported sanitizers, VM-only cases separately, isolated core/ECS tests,
Phase 2B.1 harness, Phase 2A regressions, reference fixtures and two identical
standalone headless replays. Verify no production changes or experiment dependencies.
Report exact commands, failures, skips and unverified claims.

Write docs/architecture/ECS-ENTITY-REFERENCES.md and
docs/testing/PHASE-2B-1A-VERIFICATION.md. Include runnable examples, design tradeoffs,
ownership and exhaustion reasoning, evidence and the smallest proposed public API
change. Update relevant status, provenance, limitations and coverage. Record any
new decision as proposed. Checkpoint via Mega Mind or document pending sync.
Stop for API review. No registration, storage migration, app integration, production
queue changes, commit, push or publication.
