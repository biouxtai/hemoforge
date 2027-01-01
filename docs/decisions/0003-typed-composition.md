# 0003 · Compose typed component stores at application build time

**Proposed, awaiting review.** Supersedes no ADR. ADR 0001 continues to
govern production. ADR 0002 is unaffected.

## Context

A fixed entity row forces independently developed packages to coordinate field
definitions. A faster row implementation alone cannot remove that constraint.
Blood 0.0.29 provides sealed traits, nominal type comparison and owned generic
collections. Nominal equality does not authorize converting a value between
generic types.

## Proposal

Build a private list of stores from plugin registrations. Specialize selection
on typed paths. Delegate cleanup to sealed traversal. Give the application
a noncloneable issuer and validate complete handles at use and command commit.
Use explicit serial calls under typed service layers. Start with packed sparse
storage and a keyed map for rare components. Keep placement configurable.

## Evidence and alternatives

The [assessment](../architecture/ECS-STORAGE-ASSESSMENT.md) evaluates four
implementations, hybrid placements and archetype signatures. The third-plugin
patch requires only the plugin and consumer. The [measurements](../testing/PHASE-2A-BENCHMARKS.md)
show a sparse query and memory advantage in exchange for costlier construction
and destruction in dense workloads. Aligned columns favor dense joins.
Generated columns are a viable specialization with additional relocation cost.
Retain closed rows for reference. A central type enum fails extensibility.

## Consequences and gate

Applications rebuild when composition changes. Public positional paths would
couple systems to registration order. Hide paths before stabilization. Bound
issuer lifetimes, validate cleanup through app shutdown and specify barrier
and change semantics before migration. The first proposed approval covers
only a parallel-in-development, opt-in lifecycle API. It authorizes no
production replacement or concurrent scheduler.
