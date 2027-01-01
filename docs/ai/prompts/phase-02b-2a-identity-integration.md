---
project: HemoForge
phase: "02B.2a"
title: "Integrate direct entity reference recovery"
type: implementation
instructions: [architecture, blood, safety, ecs, ecs-identity, entity-references, testing, performance, bevy-porting, licensing, documentation]
workflows: [local-checkpoint, implementation, verification, checkpoint]
packages: [hemoforge_ecs]
production_changes: true
approval_required_for_migration: true
---

# Phase 2B.2a — Integrate direct recovery into the opt-in identity API

The authorized implementation is limited to additive changes in hemoforge_ecs.identity,
supporting tests, verification tools and documentation. Keep the default row ECS,
existing consumers, facade, App, scheduler, transforms, dependencies and pins unchanged.
No component registration, new storage backend, public migration or Phase 2B.2b work.
Do not push to GitHub or any remote. Do not publish.

## Gate 1 — Preserve the reviewed baseline

Reread root and package AGENTS.md from disk, the current status and applicable guides.
Resolve the new modules by relative path even before indexing them. Reconcile Mega Mind,
the working tree, ADRs 0001 and 0003–0005, the identity contract, reference assessment,
verification reports and Blood limitations. Keep proposed decisions distinct from
accepted ones. Preserve all user edits. Follow the official Blood skill, discovery
commands and pinned Bevy inspection requirements.

Complete the [local checkpoint](../workflows/local-checkpoint.md) before implementation
or repository documentation edits. Verify the commit locally. Record the full hash.
If already in progress, do not mislabel new work as a historical baseline.

## Gate 2 — Integrate the selected design

Follow [entity reference rules](../instructions/entity-references.md). Use the direct
mode from experiments/ecs-phase-2b-1a/references.blood as behavioral evidence.
Implement idiomatic safe Blood in the actual opt-in module. Do not import experiments
or ship Pool, directory mode, canonical entries, fake tags, hardcoded labels or test
commands. Keep ownership private. No unsafe operations, raw pointers, FFI, unchecked
erasure or new native dependencies.

1. Preserve existing Issuer, World, Handle, Fault, issue, spawn, validate, despawn,
   release, close and finish contracts and existing call sites. Preserve arbitrary
   caller labels as metadata. Provide a compatible default and an explicit way to
   configure the retained-reference limit. Document the default and hard ceiling
   separately. Initially validate the tested range of 1 through 4,000,000.
   Invalid configuration must not consume an issuance.
2. Add a bounded linear reference and opaque live cursor. Support checked acquisition
   from an original Handle, retention from an existing reference, validated access,
   removal, explicit independent release and direct recovery from live slots.
   Preserve all existing stale, foreign, full and exhausted behavior. Require
   exclusive world access for admission and structural changes. Avoid API duplication
   when a proven Blood-native abstraction keeps old callers working.
3. Provide useful permit-free traversal of live births through a safe, scoped
   observation API. Demonstrate an external consumer can distinguish and select
   a specific observed birth safely without test tags, raw slots or a deferred
   cursor. Show how to retain that same birth when needed, or safely reject it
   if it changed. No mutable reentry under live borrows. Keep immediate owner
   removal possible at full quota. Specify behavior for holes, reused slots behind
   the cursor, newly live slots ahead, end, restart and retry after exhaustion.
4. Keep original handles and retained reference accounting distinct. Do not let
   a reference escape as an unmetered Handle. Check owner, bounds, liveness and
   generation on every path. Use a shared validation and retirement implementation.
   Despawning through either representation or owner traversal invalidates all
   prior representations. Release affects custody only. World close must allow
   late release without retaining the entire world.
5. Re-derive worst-case simultaneous ownership counts from actual construction
   paths, including surviving original handles across all generations, retained
   references, queued and stale values, temporary shares and shutdown. Compare
   each counter with the pinned library bound. Test tiny limits, saturated retry
   and last-generation retirement. Preserve the pinned live-token equality
   mechanism unless evidence requires a new review. No parallel safety claim.

## Gate 3 — Demonstrate the integrated API

- Run a downstream client against the actual package without overlays. Exercise
  existing 2B.1 consumer calls unchanged. Add tests using original handles and
  multiple references together, release in every meaningful order, no remaining
  external references, cancellation, foreign rejection, duplicate commands,
  capacity reuse, stale retries and issuer/world recreation. Include camera,
  targeting and queued work across frames. Keep commands test-only.
- Extend the independent model beyond one slot. Use two worlds, multiple slots,
  multiple active and queued references, mixed original handles, bounded limits,
  nontrivial release order and retirement. Track logical births without hidden
  engine references. Compare live membership, exact faults, outstanding permits,
  discoverability and cleanup after each action. Include reproducible seeded
  traces and a bounded exhaustive case. Record actual action coverage and no-ops.
- Test failed acquisition with an unchanged cursor, stale references filling the
  quota, owner cleanup during saturation, mutation between scans and safe restart.
  Verify downstream refusal of fabrication, private access, aliasing, borrowed
  escapes, cloning and unconsumed linear values using passing controls.
- Run historical 2B.1a verification in a disposable export of the checkpoint.
  Its overlay injects prototype names into the identity namespace. Keep historical
  evidence intact. Use a separate integrated test lane with no overlay, and
  document how to run each lane after adoption. Do not count historical tests as
  verification of production integration.
- Follow CONTRIBUTING.md and the previous verification procedures. Run the frozen
  checks, lint, uncached workspace and standalone core/ECS tests, release and
  separate VM-only cases, supported ASan/UBSan/TSan tests, prior identity and
  2A regression suites, reference checks, dependency graph and two independent
  display-free release demo runs. Verify the expected output and exit status.
  Review the actual production diff and disclose every skip or failure.
- Compare release workloads at 100k and 1M entities with one and three retained
  references, plus original handles alone and mixed handles. Measure creation,
  insertion, recovery, validation, permit-free traversal, failed admission,
  cancellation, release, churn and shutdown. Use identical inputs, observable
  checksums, five fresh runs where practical, ranges, median, sizes, allocations
  and peak RSS. Distinguish different work and avoid unsupported speedup claims.

## Gate 4 — Documentation, archive and stop

Index this assignment, instruction and workflow in docs/ai/README.md. Link the
new rules from ecs-identity.md. Keep local Git authorization phase-specific.
Refresh STATUS.md and ROADMAP.md, including stale phase ordering. Update the
identity contract with actual signatures, a compiled consumer example, failure
semantics and trusted dependencies. Record scoped adoption of the mechanism
from ADRs 0004 and 0005 without declaring broader migration. Keep ADR 0001 in
force and ADR 0003 outside the implementation scope. Document any material
deviation for review. Update coverage, provenance and limitations as applicable.

Write docs/testing/PHASE-2B-2A-VERIFICATION.md. Include exact commands, preflight
and checkpoint hashes, API diff, integrated results, benchmark evidence, known
limits and recommendation on readiness for 2B.2b. Checkpoint in Mega Mind or
record pending sync. Leave implementation and documentation changes uncommitted.

Follow root AGENTS.md review archive rules even on a blocked or partial handoff.
Create ../hemoforge-reviews/HemoForge-2B.2a-review-<UTC timestamp>.zip.
Include the reviewed phase-only diff from the checkpoint including new files,
the integrated source, both consumer lanes, original prototype, scripts,
fixtures, compact raw data, reports, applicable guides and ADRs, REVIEW.md and
verified SHA-256 manifest. Exclude unrelated changes and private material.
Report the absolute archive path, size, file count, SHA-256, omissions, local
commit hash, remaining worktree changes and review decision. Stop for review.
No second commit, push, publication or automatic continuation.
