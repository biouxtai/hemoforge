# 0004 · Retain a live owner for every runtime handle

**Proposed for API review.** Supersedes nothing. ADR 0001 governs existing
storage. ADR 0003 remains a supported direction for investigation.

The Phase 2A lab serial is checked but its runtime root wraps. A different
consumer can take zero and leave a repeated nonzero ID. Linear issuers alone
cannot exclude a second issuer. Labels, clocks, random values, wider counters
and released addresses permit collisions. A borrowed scope alone would need
to distinguish two simultaneously live issuers as well as prevent escapes.
Bevy's checked global WorldId counter would require shared mutable state.

Instead give every world a fresh Blood CancelSource and keep one owning
share per birth. Compare only sealed borrowed tokens, then validate the
slot and generation. Bound the total shares by construction. Retire slots
at the configured last generation, departing from Bevy's wrapping generation.
The checked issuer budget limits creation independently of identity.

[Contract and proof](../architecture/ECS-IDENTITY-LIFECYCLE.md) and
[measurements](../testing/PHASE-2B-1-VERIFICATION.md) cover the opt-in API.
The price is explicit cleanup, noncopyable handles and reliance on pinned
standard library semantics. Review these before considering app or storage
work. This proposal grants no migration approval.
