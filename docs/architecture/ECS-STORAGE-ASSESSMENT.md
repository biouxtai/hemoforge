# Extensible ECS assessment · Phase 2A

**Recommendation for review.** Keep ADR 0001 in force. Develop typed, application-composed
stores with private paths and one linear identity issuer. Use a packed sparse set for an
ordinary query driver, a keyed map for very rare components and opt-in aligned columns
for consistently dense pairs. Keep generated columns as an experiment. Defer replacing
the production world until the identity, lifetime and app integration gates below pass.

[Proposed ADR 0003](../decisions/0003-typed-composition.md) ·
[Laboratory](../../experiments/ecs-phase-2a/README.md) ·
[Verification](../testing/PHASE-2A-VERIFICATION.md) ·
[Measurements](../testing/PHASE-2A-BENCHMARKS.md)

## What currently couples packages

In `World<R,S>` the application defines every component field of R and every
resource field of S. Adding a component requires changing R or replacing it and
adapting consumers. Changes can reach constructors, explicit world signatures,
systems, `Node<C>`, app state and tests. There is no way for a third plugin to
extend an existing row through its own package. The fixed row determines
stride even for absent fields. These are separate API and storage choices.
Blood permits a different arrangement.

The existing slot map correctly rejects stale generations within a world.
Its surrounding domain comes from the caller. The [baseline characterization](../../experiments/ecs-phase-2a/bench/rows/domain_tests.blood)
demonstrates two live worlds with the same domain accepting the same handle.
Production callers must continue to allocate disjoint domains.

## Upstream behavior studied

Bevy v0.20.1, [a0577b5c6a7b208719dd761c5c6a7a539e472a97](https://github.com/bevyengine/bevy/tree/a0577b5c6a7b208719dd761c5c6a7a539e472a97/crates/bevy_ecs/src).
Paths below are under `crates/bevy_ecs/src` unless noted.

| Evidence | Contract retained or adapted |
|---|---|
| `component/{info,register}.rs`, `lib.rs` registration tests | Bevy maps TypeId to a world-local ComponentId and reuses an existing registration. The experiment rejects duplicate descriptors at construction. No hash is interpreted as a type conversion. |
| `world/identifier.rs`, `world/mod.rs` | Unique world identity matters when reusing entity indices. HemoForge requires checks on each entity operation even where a Bevy caller would carry world context separately. |
| `storage/{sparse_set,table/mod}.rs`, `lib.rs` sparse removal and filter tests | Preserve unrelated values after relocation and require the right membership. Explicit columns avoid raw type-erased table allocation and drop functions. |
| `world/mod.rs` resource initialization, `query/access.rs`, `examples/ecs/ecs_guide.rs` at repository root | Bevy initializes a unique resource, and access sets allow compatible reads or provably disjoint filters. The prototype injects typed resource values via services and serializes mutations. |
| `system/commands/mod.rs` and `world/command_queue.rs` | Keep delayed visibility and correct ownership on application or discard. Use bounded typed queues. No byte packing or foreign callbacks. |

## Registration is independent of layout

The [list implementation](../../experiments/ecs-phase-2a/pkgs/lab/list.blood)
builds a nested value of type `Link<A,Link<B,End>>`. Application calls infer this
type. The list owns one column per registration, with zero live entities required.
Its **length and types are fixed at build time**. Entity membership is independent
and changes at runtime.

1. Each package supplies a generic register function wrapping whatever tail the
   caller provides. The sealed `Has<T>` trait recursively compares the nominal
   types with `std.mem.same_type`. The issuer validates every registration before
   spending an ID. The recursive uniqueness check has quadratic worst-case comparisons
   in type count, with opportunities for compile-time folding.
2. A sealed `Select<T,L>` is implemented on `Head` and `Tail<P>`. The path acts as
   compiler-checked evidence that list L contains T at that position. Moving dispatch
   to the path avoids overlapping implementations on a common list type.
   Substituting the wrong type or a missing path fails at compilation. The equality
   check in step 1 never authorizes a cast.
3. Systems take only their own typed path and generic state. A join scans one store
   and probes another by validated entity. The application currently spells the paths
   and selects the driver. The storage layout is an explicit per-registration choice.
   No runtime type objects, generated master schema, binary loading or file scanning.
4. The library owns cleanup through sealed recursive `Stores.clear_slot`. Every
   registered column receives the removal before a slot can be reused. This costs
   O(registered types) per despawn, even for nearly empty entities.
5. Resource dependencies are declared in `needs` and supplied with `provide`.
   `Rules.Day` and `Sky.Night` supply typed, read-only policies. The control fixture
   also composes a forwarding layer. A mutable world-owned resource registry,
   persistence of resource changes and a generalized system registry remain open.

### Integration proof

[Exact forward diff](../../experiments/ecs-phase-2a/third.patch) contains both
new files under `pkgs/eclipse` plus the consumer manifest and wiring.
The first build uses `let tail = lab.End {}`. The second uses
`let tail = eclipse.register(mode,lab.End {})`. Both continue to call

```blood
let stores = reserve.register(mode,sun.register(other,move tail))
```

The consumer adds the dependency, constructs the shield path after the two
existing paths, provides Sky.Night and invokes protect. It checks strength and
cleanup after recycling. The earlier packages have no knowledge of the new
type. A rebuild specializes the new list. The application is the manual list of
plugin calls. Appending at the tail preserves paths. Reordering plugins can
require rewiring paths in the application. Never persist a path as a stable ID.

### Options and outcomes

| Layout | Association and lookup | Structural change | Principal tradeoff |
|---|---|---|---|
| ADR 0001 rows | Fields in one closed row | Mutate option or swap-remove row | Excellent simplicity and dense lifecycle performance. Fails independent extension. |
| Packed | Typed `Vec<Cell<T>>` and slot → position+1 | Swap-remove, repair relocated index | Contiguous positive matches. Index grows to high-water slot, even for a rare value. |
| Aligned | Slot-indexed `Vec<Option<Cell<T>>>` | Fill or take one cell, no unrelated relocation | Simple paired access. Holes consume whole cells and iteration scans them. |
| Keyed | Blood `Map<u64,Cell<T>>` on validated internal slots | Replace/remove return previous owner. Scan values_view. | Avoids high-water index for rare types. Hash lookups and deletion are expensive at high occupancy. |
| Generated | `@derive(std.SoA)` splits slot, payload and tick vectors behind a sparse index | Generated push and swap_remove, checked reverse-map repair, scoped replacement | Fast single-field scans, more allocations and relocation work. Generation changes one column's layout only. |
| Hybrid | Choose per link. Same typed lookup and lifetime rules | Same cleanup across unlike stores | Most useful compromise here. Results depend on density and join direction. |
| Archetype tables | Would need typed bundles per signature and an entity-to-table directory | Reserve destination, move intersection, drop removed values, repair both locations | Untested. Generating one table per possible signature can require 4,096 for 12 optional types. A closed enum of signatures moves the extension problem. A grouped table for a stable hot bundle merits later study. |

These implementations share world identity and the registry so differences in
storage can be isolated. The benchmark binary contains all layouts. Its column
descriptor holds inactive empty collections too. The generic trait write
workaround swaps a descriptor out and back around an infallible owned write.
This adds work on insertion. A future alternative is specialization by backend
type, provided compile time and code growth remain acceptable.

| Downstream criterion | Rows | Packed | Aligned | Keyed | Generated | Hybrid |
|---|---|---|---|---|---|---|
| Independent component registration and package systems | Fail | Pass | Pass | Pass | Pass | Pass |
| Separate consumer, all four memberships, replacement, removal, queued changes, destruction and reuse | Untested as this fixture | Pass | Pass | Pass | Pass | Pass |
| Third package adds component, typed resource, system with application changes only | Fail | Pass | Pass | Pass | Pass | Pass |
| Headless filtered join, resource injection and serial repeatability | Untested as this fixture | Pass | Pass | Pass | Pass | Pass |

Hybrid passes cover the actual combinations in the consumer fixture, with the
shield using the driver's layout. Benchmarks also select keyed storage on ten
cold types. The model replays identical traces across all 16 ordered
pairs of driver and probe layouts. This covers the two-store combinations
but leaves larger permutations and arbitrary plugin payloads unverified.

## Safety boundaries

- **Compiler.** Linear issuers and worlds require consumption. Borrowed reads
  exclude edits and structure changes while live. Sealed traits prevent downstream
  implementations from falsifying selection or skipping cleanup. Mutable access
  to proven disjoint fields works. A [test-only specialized join](../../experiments/ecs-phase-2a/pkgs/lab/pair_tests.blood)
  resolves two packed indices independently and mutates both cells in one
  call through distinct field paths. This also works after relocation. Passing
  the same world twice for mutation is rejected. The general path API does
  not prove arbitrary paths disjoint. Keep writes serial. A future generated
  binding could specialize on the application layout and expose only scoped
  payloads after validating both memberships and reserving both write stamps.
- **Runtime.** The owner is a runtime-root-issued realm ID plus a checked serial.
  The caller's domain is metadata. Index, live bit, generation and owner are checked.
  A spent issuer stays exhausted. A slot at its last generation retires with a
  zero tombstone. The maximum is one million slots per world and one million
  items per bounded queue. Duplicate registration, invalid generations and
  full queues have explicit failure paths. Cell writes refuse tick overflow.
  The verifier checks live membership, queue order, free-list and reverse-index
  invariants. Destructors for ordinary owned values remain Blood's responsibility.
- **Lifetime assumption.** `std.sync.next_unique_id` wraps at 64 bits per runtime
  root. Zero is rejected. A value after a complete wrap could repeat. Restrict
  handles to one runtime and one long-lived issuer per application. Do not
  exchange IDs across restarts or reuse them as network credentials. Rejecting
  zero alone cannot guarantee non-reuse after wrap. Establish a fail-closed
  issuer lifecycle before production. Budget tests exercise serial exhaustion,
  not 2^64 runtime allocations.
- **Ownership.** `put` returns the previous value on success and the input on
  rejection. `remove` moves the owner out. `get` lends a view. `each` passes
  the value by read borrow and an ID by value, including vector-of-string payloads.
  Linear component payloads are outside the tested contract. Limit untrusted
  payload bytes and callback arithmetic separately. The benchmark and fixtures
  use bounded data. No allocator-failure rollback or formal proof is claimed.
- **Visibility.** Typed `Batch<T>` may collect writes during a shared read.
  Commit consumes it in FIFO order and returns a receipt for every operation.
  The separate despawn queue revalidates targets at flush. The caller orders
  these barriers. There is no transactional rollback across commands or global
  cross-type ordering. Production removal remains LIFO.
- **Tracking.** Successful inserts and replacements stamp a nonwrapping per-world
  tick on that component. A query compares the present stamp with a prior
  snapshot. Removal clears presence. Removal streams, added-vs-modified state,
  consumer cursors and snapshot provenance remain future work.

## Decision and Phase 2B review gate

Safety and correctness rule out unchecked heterogeneous access and require a
clear issuer lifetime. Typed registration and checked ownership satisfy the
downstream experiment. They preserve package independence through static
composition. Dynamic loading and full Bevy scheduling are separate concerns.
A fast closed row still fails the primary extension requirement.

At one million entities the packed-plus-keyed combination reduced sparse paired
query time to 0.102 ms from 1.898 ms for fixed rows. The dense comparison
went the other way, 4.128 vs 2.572 ms. Dense despawn also cost 23.047 vs
7.022 ms. Keep the baseline as a reference. The [repeat measurement](../testing/PHASE-2A-BENCHMARKS.md#repeat-measurement)
also found no end-to-end sparse speedup. Both joined types were packed.
The keyed stores held the ten cold types. This comparison cannot isolate
the effect of keyed storage on join time.

1. **First approval requested for Phase 2B.** Add only an opt-in identity and
   entity-lifecycle module alongside ADR 0001 in `hemoforge_ecs`. Specify the
   application issuer's creation, lifetime and exhaustion. Test foreign
   collisions, repeated labels, retired slots and cleanup against the oracle.
   Leave current World, Entity, consumers and exports in service. Stop and
   review the identity API before replacing any existing path.
2. After that review, hide paths behind application-local typed bindings.
   Port a minimal packed and keyed pair behind an opt-in world. Compare
   specialized disjoint access with serialized updates on the same trace. Measure
   descriptor swaps, registration compile growth, sparse deletion and realistic
   churn. Keep aligned and SoA variants experimental until measurements justify
   them. Require the two-to-three plugin replay and safety suite on every change.
3. App currently owns `T: Discard` and stores noncapturing, infallible callbacks.
   A linear world cannot simply replace T. Evaluate a linear owner outside App
   with scoped stage dispatch versus a linear app with explicit shutdown. Test
   failed startup and cleanup. Declare read/write and structural access before
   considering parallelism. Stored function pointers cannot capture service
   environments. Prefer explicit stage calls under providers for now.
4. Keep time math independent. Inject a fixed snapshot through a typed service.
   Transform currently wraps every row in `Node<C>`. Explore independent local,
   parent and global columns, orphan cleanup and cycle checks at a defined barrier.
   Preserve the middle-deletion test and queued linear traversal work. Change the
   facade only after headless replay and independent ECS tests pass on both paths.
5. Gate any cutover on explicit approval, a versioned migration guide, repeated
   deterministic ordering, nontrivial ownership stress, resource and change
   semantics, operational limits and workload budgets. Retain ADR 0001 until a
   verified migration explicitly supersedes it.
