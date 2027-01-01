# Entity references and owner access

Apply alongside [ECS identity](ecs-identity.md) for new reference and iteration
APIs. Keep production limitations documented until an approved change ships.

- The world controls entity lifetime. Releasing the last external reference or
  losing a deferred target must leave every live entity discoverable and removable
  by its world owner. A world must never need to close to reclaim a live slot.
- Separate temporary observation, retained references, lifecycle authority and
  persistent identifiers. A reference alone grants no mutable world access.
  Preserve ownership and generation validation at use and at deferred commit.
- Ordinary traversal and owner cleanup must work without external permits.
  Bound independently retained references. Include stale, queued and temporary
  shares in the safety argument. Moves transfer custody. Release each owner once.
- Reject invalid acquisition before mutating counters or consuming cursor progress.
  Preserve other references on cancellation. Removing a birth invalidates every
  representation of it. Never silently retarget a saved identifier after slot reuse.
- State whether a traversal is live or a snapshot. A cursor is a position, never an
  entity identity. Use a validated retained target for later actions on a specific
  birth. Specify structural changes, iteration order, restart and end behavior.
- Keep storage representation private and independent of public references.
  Measure retained-reference costs separately from borrowed traversal. Recheck
  trusted standard library equality and ownership semantics on toolchain changes.
