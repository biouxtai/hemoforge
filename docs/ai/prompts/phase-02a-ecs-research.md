---
project: HemoForge
phase: "02A"
title: "ECS Architecture Research and Prototyping"
type: research
instructions: [architecture, blood, safety, ecs, bevy-porting, licensing, performance, testing, documentation]
workflows: [research, implementation, verification, checkpoint]
packages: [hemoforge_ecs, hemoforge_transform]
production_changes: false
approval_required_for_migration: true
---

# HemoForge Phase 2A — Research and prototype an extensible ECS

Work in the current HemoForge repository. Execute the research, implement runnable
prototypes, test them and make an evidence-based recommendation. Stop before any
production ECS migration. This assignment takes priority over the transform rewrite
queued in [the roadmap](../../roadmap/ROADMAP.md). Preserve that work in the backlog.

## Establish the baseline

Follow AGENTS.md. Read README.md and docs/roadmap/STATUS.md first. Check git status,
preserve user changes and reconcile Mega Mind, CONTRIBUTING.md, the roadmap, ECS
documentation, ADR 0001, benchmarks, Blood limitations, upstream pin and porting matrix.
Use repository pins, the official Anomaly Blood skill and the required Blood discovery
commands. Never silently change toolchains or dependencies. Inspect the pinned Bevy
source and tests for component identity, registration, storage, resources, query access
and deferred mutation. Record the relevant paths and revision.

Run the existing verification and release benchmark procedures before making changes.
Record the checkout revision, local differences, environment, commands and failures.
Keep World<R, S> intact as the production baseline. Identify what a downstream package
must currently edit to add a component. Distinguish constraints of the current API,
storage layout and compiler.

Add the pending transform regression in tests only. Delete a middle ancestor while
children and grandchildren survive. Check both dense orders, rotated nonuniform scales,
orphan policy and independent expected matrices. Capture star and bounded deep-chain
timings. Start small and cap the quadratic baseline. Record failures without rewriting
production transforms or weakening expectations.

## Investigate safe Blood designs

Keep experiments in an isolated directory such as experiments/ecs-phase-2a with its
own documented commands. Keep them out of production dependencies and exports.
Use native, safe Blood throughout the prototypes. No project-authored unsafe, raw
pointers, unchecked casts, FFI, Rust implementation shortcuts or hidden native helpers.

Use small positive and negative probes to establish what the pinned compiler supports.
Prioritize cross-package type identity, typed heterogeneous storage, registration,
generic composition, disjoint mutable access, relocation and ownership of nontrivial
payloads. Evaluate effects, handlers, regions, specialization and compile-time generation
where they could solve a specific problem. Check blood guide, blood pkg search,
blood map --sig and blood show before adding helpers. Save minimal reproductions,
commands and exact diagnostics. Distinguish an unresolved probe from a compiler bug.

Separate the registration problem from the storage problem. A sparse set alone does
not prove that independent plugins can extend a world. Compare typed sparse sets,
archetype tables, a hybrid and any promising Blood-native alternative. Explain how each
would associate types with stores, validate access and handle structural changes.

Build at least two materially different runnable safe prototypes beyond the existing
baseline. Start with typed sparse sets and a second viable design such as typed tables
or compile-time composition. If one route fails, try another. If two cannot be made
runnable, deliver the working subset, minimized blockers and an explicit incomplete
result. Never count the baseline, a design sketch or a renamed variant as a second
prototype.

## Prove extensibility with the same downstream fixture

1. Create two independent packages defining BloodReserve and SunlightSensitivity.
   Neither depends on the other. Each supplies its own registration and system.
2. In a separate consumer package, compose both and query entities with both components.
   Create entities with neither, either and both. Check membership and values after
   insertion, replacement, removal, deferred mutation, destruction and slot reuse.
3. Add a third plugin with a new component, resource and system. Show the exact diff
   required to integrate it. Only the new plugin and application wiring may change.
   Verify the engine, prior packages and existing schemas remain unchanged. Disclose
   generated registries, rebuild requirements and any manual type lists.
4. Run the fixture headlessly without the production app or facade. Demonstrate typed
   resource access, a filtered join and repeatable system ordering. Compile-time
   plugin composition is acceptable. Dynamic binary loading is outside scope.

For each prototype, mark each criterion passed, failed, blocked or untested. A closed
central schema fails extensibility even if it benchmarks well.

## Verify safety and measure tradeoffs

Use a simple independent reference model and reproducible multi-slot operation traces.
Compare results and state after each step. Exercise stale handles, two worlds with
matching slot and generation values, reused caller domains, duplicate registration,
missing types, conflicting borrows, query invalidation, deferred operations against
recycled entities, relocation, cleanup and exhaustion with small test limits. Check
that rejected operations leave valid state. For compile-time rejections, verify the
expected diagnostic and include a passing control. Separate guarantees enforced by
the compiler, runtime checks and caller obligations.

Benchmark equivalent operations with identical inputs, seeds, profiles, warmups and
repetitions. Verify result counts and checksums first. Include dense and sparse
populations, many types, spawn/despawn, component churn, single and paired queries,
filtered joins, resource access and representative failures. Measure change tracking
if implemented. Start small and scale toward the existing million-row case where
practical. Bound runtime and memory. Report medians, spread, peak memory, build time
and binary size. Record allocations and cache measurements when available. Separate
process totals from storage costs. Mark unsupported operations and unmatched workloads
explicitly. Do not rank designs on incomparable numbers.

## Deliver and stop at the decision

- Leave reproducible probes, prototype code, downstream fixtures, tests, benchmark
  commands and compact machine-readable results. Exclude build products and caches.
- Write docs/architecture/ECS-STORAGE-ASSESSMENT.md with a comparison matrix, safety
  boundaries, integration diffs, evidence, open questions and a recommendation using
  AGENTS.md priority order. Explain consequences for change detection, scheduling,
  plugin independence and migration of app, time, transforms and facade. Recommend
  deferral if no candidate meets the safety and extensibility requirements.
- Write docs/testing/PHASE-2A-VERIFICATION.md and docs/testing/PHASE-2A-BENCHMARKS.md.
  Update docs/roadmap/STATUS.md, roadmap, limitations, provenance and coverage as applicable.
  Label experimental capabilities clearly. Use a proposed numbered ADR for a candidate
  architecture. Keep ADR 0001 in force pending an explicit migration decision.
- Rerun bash tools/verify.sh, required check, lint and tests, standalone ECS tests,
  supported sanitizers, relevant reference fixtures and the standalone headless demo.
  Run the built demo twice with identical inputs and compare outputs and exit status.
  Verify isolated experiments separately. Inspect the final diff for user edits,
  production changes and accidental dependencies.
- Checkpoint in Mega Mind or record the pending sync in docs/roadmap/STATUS.md. Report exact
  commands, outcomes, skips, blockers, changed files, recommended architecture and
  the smallest Phase 2B migration step requiring approval. Do not migrate production,
  implement parallel scheduling, push or publish.
