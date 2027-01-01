# Porting matrix

Every reference below uses B = Bevy v0.20.1 a0577b5c6a7b208719dd761c5c6a7a539e472a97.
See UPSTREAM.md for setup. All implementations are independent.

| Upstream subsystem | HemoForge subsystem | Revision | Status | Strategy | Coverage | Differences | Safety | Tests | Limitations | Remaining |
|---|---|---|---|---|---|---|---|---|---|---|
| Entity and diagnostics | core, ecs | B | Foundation | Limit, Error, SlotMap | Bounds and generations | Caller domain | Retirement and birth bound | checked budgets, exhaustion, Rust fixture | No automatic domain allocator | Test domain reuse policy |
| bevy_math | math | B | Foundation | Pure Blood math plus Pose | vectors, matrices, quaternion, TRS, inverse, geometry via dependency | Checked inverses | Optional failure | basis, quarter turn, inverse properties, Rust fixture | f32 pose | More extreme inputs |
| bevy_ecs storage and queries | ecs | B | Foundation | Generic row | CRUD, joins, exclusions, resources, version | Static fields | Scoped edits | model, replacement, probe, benchmark | Whole-world version | Sparse workload comparison |
| schedule, commands, messages | ecs | B | Foundation | Serial callbacks, stack, FIFO batches | Stages, deferred removal, send/drain | LIFO removals | Bounded queues | recycling, ordering, messages | Single consumer | Access declarations before parallel work |
| bevy_app | app, hemoforge | B | Foundation | Explicit lifecycle | Plugins, start, fixed, update, stop | Prerequisites installed first | Phase checks | dependency, ordering, rejected frame, replay | Infallible callbacks | Fallible system design |
| bevy_time | time | B | Foundation | Integer accumulator | Real, manual, scaling, timer, pause | Drops excess ticks | Checked elapsed | overstep, catchup, simulated service | One hour input cap | Compare long traces |
| bevy_transform | transform | B | Foundation | Ancestor walks | TRS, parent, detach and reparent | Orphan keeps local | Validate chain | cycle, orphan, noncommuting reparent | Quadratic chains | Iterative linear propagation |
| Minimal application | examples/headless | B | Demonstrated | Composition | Six ticks without display | Explicit loop | Bounded deterministic inputs | replay and external cmp | Single scenario | Expand replay fixtures |
| Rendering and other backends | Future modules | B | Deferred | Optional plugins | None | Undecided | Review native boundaries | None | Outside cycle | See roadmap |

## Phase 2A comparison only

B is the same immutable revision above. ADR 0001 remains in force. These
[experimental results](../architecture/ECS-STORAGE-ASSESSMENT.md) do not
extend production API coverage.

| Upstream subsystem | HemoForge subsystem | Revision | Status | Strategy | Coverage | Differences | Safety | Tests | Limitations | Remaining |
|---|---|---|---|---|---|---|---|---|---|---|
| Components and registration | lab.Link and Select | B | Experimental | Sealed traits, typed paths | Independent registration and joins | Compile-time wiring, duplicate rejection | No conversion by runtime ID | Two/three plugin replay, nominal and negative probes | Explicit paths, rebuild | Hide path positions |
| World and entities | lab.Realm and World | B | Experimental | Linear issuer and world | Reuse, capacity, retirement, foreign rejection | Per-application lifetime | Checked serial, runtime ID assumption | Equal-domain and exhaustion tests, 128 seeds × 16 layout pairs | Runtime root wrap | Review issuer contract |
| Tables and sparse storage | lab.Column | B | Experimental | Packed, aligned, keyed and generated | Insert, replace, remove, relocate and filter | Per-type placement | Bounded slots and reverse-index checks | Trace model, specialized mutable pair, million-row runs | No arbitrary archetype migration or general mutable join | Profile realistic workloads |
| Commands and tracking | lab.Batch, World.flush | B | Experimental | Per-type FIFO receipts and write stamps | Deferred writes, destruction and visibility | Caller orders barriers | Generation recheck and owner recovery | Heap payload, stale and full queues | No removal history or global order | Define barrier contract |
| Resources and scheduling | consumer, eclipse, control | B | Experimental | needs and provide, explicit calls | Typed read policies and serial order | Lexical service scope | Borrow rejections | Consumer, layer and negative controls | Stored effectful fn blocked | Linear app lifecycle and access declarations |
| Transform propagation | hemoforge_transform | B | Regression only | Unchanged ancestor walks | Middle deletion, both orders | Local pose preserved | Handles rechecked | Two branches, literal matrices, capped chain | Quadratic | Retain traversal rewrite in backlog |

## Phase 2B.1 · Opt-in API review

| Upstream subsystem | HemoForge subsystem | Revision | Status | Strategy | Coverage | Differences | Safety | Tests | Limitations | Remaining |
|---|---|---|---|---|---|---|---|---|---|---|
| WorldId, EntityGeneration, command cleanup | [hemoforge_ecs.identity](../architecture/ECS-IDENTITY-LIFECYCLE.md) | B | Opt-in | Retained source per world | Issue, spawn, validate, despawn, shutdown | Linear handles and permanent retirement | Live token equality and bounded shares | [Traces, consumer, refusals](../testing/PHASE-2B-1-VERIFICATION.md) | Test-only deferred harness, legacy domains unchanged | Identity API review |

## Phase 2B.1a · Research only

| Upstream subsystem | HemoForge subsystem | Revision | Status | Strategy | Coverage | Differences | Safety | Tests | Limitations | Remaining |
|---|---|---|---|---|---|---|---|---|---|---|
| World::get_entity and iter_entities | [Recovery experiment](../architecture/ECS-ENTITY-REFERENCES.md) | B | Isolated | Canonical directory vs live slots | Discover, retain, remove, release | Linear quota and live cursor | Owner and generation checks, independent saturated cleanup | [Consumer, model and refusals](../testing/PHASE-2B-1A-VERIFICATION.md) | Existing API still strands unreferenced entities | Review ADR 0005 |
