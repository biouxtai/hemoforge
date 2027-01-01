# ECS contracts

World<R,S> owns a dense std.SlotMap<R>, resource value S and bounded pending
entity stack. R registers a schema at compile time. Use one Option field per
component kind, or mandatory fields for invariants. The field defines identity.
Two fields of the same type are separate roles. No runtime type erasure.

Spawn moves a row into storage. Entity combines caller-supplied world domain
and the private generational key word. Never reuse a domain while handles can
escape, including after resetting or cloning state. IDs are internal references,
never permissions for clients. World.entity returns a transient dense position's
ID. Retain the ID across edits, never the position.

Read with get or count. Use edit for exclusive access, apply for an owned
payload and query for filtered writes. Assignment to Some inserts or replaces,
None removes. Predicates express joins and exclusions. Mutation callbacks
cannot mutate world structure through the active borrow. Collect IDs and
defer_remove outside iteration. Flush pops in reverse submission order,
rechecking generations. Duplicate or obsolete commands are harmless.
Despawn moves out the entire row and fills its gap from the end.
The wrapping version is a coarse dirty indicator for row writes, including
no-op edits. Resources and command enqueue do not affect it.

World.valid checks capacity and dense key/index correspondence. It cannot
check arbitrary user schemas or the standard library free list. Row type,
ID, schema, query and scheduling tests live beside their implementations.
See ADR 0001 and the single-slot model for rationale and coverage.

## Phase 2A review

The isolated [storage assessment](ECS-STORAGE-ASSESSMENT.md) demonstrates an
alternative to editing a common row for every plugin. The [proposed ADR](../decisions/0003-typed-composition.md)
has no production effect. In particular, callers must still enforce domain
uniqueness. Reusing a domain and matching slot generations can admit a foreign
handle. This was reproduced in the isolated baseline harness.
