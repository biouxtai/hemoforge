# 0001 • Dense typed rows and serial mutation

Accepted for the foundation. Bevy supports tables, sparse sets and dynamic
component identity. Porting type-erased columns would require a separate
safety argument for alignment, relocation, type checks and drop behavior.

The probe grew both Vec and SlotMap to 10,000 typed pairs, changed disjoint
fields and checked swap relocation. A flat vector with tombstones could keep
indices stable but needs generations, a free list and hole handling. Dense
SlotMap supplies these and retires exhausted slots. A sparse set per component
would require coordinating removal across stores. Archetypes would need
migration and more schema machinery. Prefer SlotMap now despite insertion
cost. See testing/release.txt for construction timings. Vector push omits
identity bookkeeping and cannot measure the cost of a complete alternative ECS.

The compiler generates Copy/Eq implementations and specializes generic rows.
Explicit fields replace reflection, custom component derives and runtime type IDs.
This trades dynamic registration and column locality for simple exclusive access.
Serial callbacks avoid an unsafe parallel scheduler. Reconsider columns after
measuring sparse workloads. Do not expose mutable row views across structural edits.
