---
project: HemoForge
phase: "02B.1"
title: "Opt-in world identity and entity lifecycle"
type: implementation
instructions: [architecture, blood, safety, ecs, ecs-identity, bevy-porting, testing, performance, documentation, licensing]
workflows: [research, implementation, verification, checkpoint]
packages: [hemoforge_ecs]
production_changes: true
approval_required_for_migration: true
---

# Phase 2B.1 — Opt-in world identity and entity lifecycle

Execute only when explicitly assigned. The production flag permits only an additive,
opt-in identity and lifecycle module inside hemoforge_ecs, its minimal exposure,
tests and documentation. Keep existing World<R,S>, Entity, constructors, exports,
queue order, dependencies and consumers working unchanged. Keep ADR 0001 in force.
Do not accept ADR 0003 on the user's behalf. Stop at API review.

## Reconcile and integrate

Follow the root guide. Compare the working tree, including untracked files, with
Mega Mind, current status, ADRs 0001 and 0003, the Phase 2A assessment, verification,
benchmarks and Blood limitations. Check existing implementations before editing.
Preserve local changes, the loose historical prompt and original measurements.
Use a clean source copy including untracked project files for destructive test
harnesses. HEAD alone may omit most of the engine. Never clean the user's checkout.

Merge these documentation changes in place, preserving current paths and edits.

1. Index this assignment and the [identity guide](../instructions/ecs-identity.md)
   in docs/ai/README.md. Add a required relative link to the guide in
   docs/ai/instructions/ecs.md for ECS identity, registration, storage and migration
   work. Avoid duplicate entries. If equivalent guidance exists, reconcile it.
2. Verify links, routing, metadata and package names. Record the active scope in
   STATUS.md without rewriting completed assignments or prior measurements.

Check the pinned Blood compiler and official skill. Use the discovery commands in
the Blood guide. Inspect pinned Bevy world identifiers, entity generations and
deferred cleanup. Reproduce the Phase 2A equal-domain characterization unchanged.
Document why that legacy case remains possible and show rejection on the new path.

## Resolve the issuer boundary first

Inspect the lab issuer and pinned implementation of std.sync.next_unique_id.
The Phase 2A report describes a wrapping runtime-root counter shared beyond the
issuer. A checked world serial protects only one issuer. A different issuer can
miss zero entirely if another consumer advances the source. Do not infer root
uniqueness from linear ownership, or use the unavailable std.rt.alloc_unique_id.

Before exposing an API, write a short invariant and demonstrate how every public
construction path enforces it. Consider a scoped authority that prevents handles
from crossing issuer lifetimes, or a genuinely non-reusable root with checked
serials. Verify proposed Blood features with runnable probes. Include independent
application instances, successive issuers, shutdown, recreation and runtime
boundaries. Show how an external consumer is prevented from mixing handles.
A documented single-issuer convention, resettable counter, random label, address,
clock or wider wrapping integer alone is insufficient.

Use a test-only deterministic small source to force repeated root labels, including
a sequence where a different consumer receives zero. Exercise the real decision
logic. If the design removes that source, show why the sequence is irrelevant and
test the equivalent scope boundary with passing controls and negative probes.
Do not add public test constructors, process-wide mutable globals, unsafe code,
FFI, new dependencies or toolchain changes.

If safe enforcement cannot be demonstrated, keep the candidate isolated under
experiments/ecs-phase-2b-1, with no production exposure. Deliver the probes,
counterexample, verified subset and smallest missing capability. Continue all
independent documentation and tests. Report the API gate as blocked.

## Implement the smallest lifecycle

- Keep the issuer privately constructed and noncloneable. Specify who owns it,
  how worlds are issued, which operations consume owners and how shutdown works.
  Keep the owner outside the current App. Its T: Discard contract needs later review.
- Provide bounded world creation, spawn, liveness validation, despawn, reuse and
  teardown. Use opaque handles and typed failures for recoverable errors. Specify
  capacity, reserved values, last usable serial and last usable generation.
- Check before arithmetic and mutation. Retire a slot permanently on generation
  exhaustion. Issuer exhaustion must stay terminal for that authority. Preserve
  valid worlds and cleanup after failed issuance. Define rejected-operation state,
  ownership and any deliberately consumed serials. Never revive an old handle.
- Demonstrate deferred revalidation with a small test harness. Queue a target,
  remove it, reuse its slot and attempt commit. Verify the replacement survives.
  Test foreign targets, canceled work and shutdown cleanup. Do not build a new
  production command framework.

## Evidence required for review

1. Exercise identical labels, slot and generation across worlds and issuers,
   live and destroyed owners, recreation, zero and invalid limits, full capacity,
   repeated removal, retired slots, final valid issuance and repeated failures.
   Include nontrivial owned test payloads for cleanup where applicable.
2. Compile a downstream consumer. Verify private construction, invalid cloning,
   borrow violations and scope escapes with expected diagnostics and successful
   controls wherever the design relies on static enforcement. For runtime defenses,
   verify typed rejection and unchanged unrelated state.
3. Compare deterministic multi-world traces against an independent model keyed by
   birth history. Check historical handles, ownership, counts and free/retired
   slots after each operation. Record seeds, bounds, transitions and failures.
   Include a short exhaustive tiny-limit run. Preserve the Phase 2A model.
4. Follow CONTRIBUTING.md and the Phase 2A verification record. Run baseline and
   final verification, check, lint, uncached ordinary and release tests, supported
   ASan/UBSan/TSan runs, isolated core plus ECS tests, package graph, relevant
   reference fixtures and the Phase 2A plugin and refusal suite. Build and run the
   standalone release demo twice without display variables. Compare exit codes
   and output. Record skipped VM cases separately. Inspect the diff and untracked
   files for accidental changes, including experiment dependencies.
5. Measure issuance, spawn, validation, rejection, reuse and destruction on bounded
   equivalent traces. Record release settings, repetitions, spread and memory.
   Avoid comparing a bare lifecycle to a populated world as a storage speedup.

## Deliver and stop

Write docs/architecture/ECS-IDENTITY-LIFECYCLE.md with the actual API, a minimal
consumer, the invariant, failure table, enforcement evidence, trusted assumptions
and unresolved risks. Write docs/testing/PHASE-2B-1-VERIFICATION.md with exact
commands, results and measurements. Update affected coverage, provenance, status
and limitations. Record significant new decisions in a proposed numbered ADR
using the next available number. Checkpoint in Mega Mind or document pending sync.

Report ready for API review or blocked, explain why, and list the exact public diff
and remaining legacy risks. No storage migration, component registry, facade or app
changes, transform rewrite, parallel scheduling, commit, push or publication.
