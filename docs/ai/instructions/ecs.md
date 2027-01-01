# Ecs

Read [ECS identity and storage boundaries](ecs-identity.md) for all ECS identity, registration, storage and migration work.

## ECS architectural requirements

Keep the general-purpose ECS open to independently developed packages. A game or
plugin must be able to add components, resources and systems without editing engine
source, an existing entity schema, a closed list of component types or unrelated
packages. An application may explicitly compose plugins at compile time. Runtime
loading of binaries is a separate capability.

Use this acceptance test for extensibility. Two packages independently define one
component each. A third package queries both on the same entity. A new plugin can
then add another type without changing either original package or the engine.
A fixed-schema store may serve as a reference or optional optimization.

The long-term public API must support all of the following.

- Create and destroy entities at runtime. Insert, replace and remove components
  at runtime in arbitrary valid combinations. Keep component and resource access typed.
- Compose queries and filters, track changes per component and defer structural
  changes with defined ordering and visibility.
- Declare system access explicitly or infer it safely. Support deterministic execution
  on request and preserve a path to parallel scheduling and alternative storage layouts.

Document which requirements are implemented, experimental or blocked in the porting
matrix. Keep the standalone ECS usable without the app, facade or platform services.

## ECS safety requirements

Enforce ownership and access rules at compile time when practical. Otherwise perform
explicit runtime checks with defined failure behavior. Test both enforcement paths.

- Reject stale and foreign handles, including collisions between worlds with matching
  slot and generation values. Define how world identities survive reuse or exhaustion.
- Prevent invalid type conversions, missing-component misuse, unchecked indexing,
  conflicting mutable access and references that outlive removal or relocation.
- Prevent iterator invalidation. Reject or defer incompatible structural changes
  during queries. Revalidate deferred operations at application time.
- Validate identifier, generation and capacity limits. Test failure paths for partial
  mutations, lost ownership and cleanup errors.

Keep type identity and storage access safe across package boundaries. The safety
requirements in the safety guide also apply to experiments and generated code. Never bypass them
through unchecked type erasure, pointer manipulation, unsafe casts or FFI.
