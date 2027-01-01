# ECS identity and storage boundaries

Read alongside [ECS requirements](ecs.md). Apply these requirements to new ECS
designs. Keep documented limitations of the ADR 0001 implementation visible until
a separately approved migration replaces it.

## Identity and ownership

- The engine owns runtime identity. A caller label is metadata. It confers no
  authority. Prevent foreign access even when two worlds share labels, slots and
  generations. Include separately created issuers and issuer recreation in the contract.
- Keep handle construction private. Validate the owner, slot bounds, liveness and
  generation before use and again at deferred commit. Static exclusion may enforce
  an equivalent invariant. Never expose unchecked paths to downstream packages.
- Define the entire lifetime in which handles can be compared or presented. Either
  prevent reuse throughout that lifetime or enforce isolation between lifetimes.
  A noncloneable issuer does not by itself prevent construction of another issuer.
- Check every finite identity source before reuse. Permanently stop issuance in
  an exhausted namespace or retire a spent slot. Preserve existing valid operations
  and cleanup. Rejecting zero, relying on low collision probability or asking callers
  to coordinate counters cannot establish non-reuse.
- Keep runtime handles separate from save, replication and external identifiers.
  Compare replay outcomes using deterministic logical labels. Never require runtime
  identifiers to remain equal across launches.

## Composition and migration

- Keep typed registration independent of storage placement. Hide positional paths
  behind bindings before API stabilization. Reordering registration must never
  silently select the wrong component. Keep third-party packages independent.
- Allow backend choices to evolve. Measure representative densities, churn, join
  direction, build costs and whole-lifecycle costs before choosing placement.
  Distinguish measured workloads from assumptions about individual backends.
- Introduce independently testable increments. Keep legacy consumers working until
  explicit cutover approval. Document the review boundary, compatibility evidence
  and remaining risks for each increment. An accepted direction alone cannot
  authorize migration.
