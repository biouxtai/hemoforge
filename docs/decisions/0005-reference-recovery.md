# 0005 · Recover references from live world state

**Proposed for review.** Supersedes nothing. Existing production storage
remains under ADR 0001. ADRs 0003 and 0004 remain proposed.

A released last handle can strand a live entity until world shutdown. Keep
lifetime with the world and permit recovery regardless of consumer cleanup.
Prefer checked reacquisition from live slots with a bounded permit pool and
a separate owner traversal that can remove even under saturation.

The canonical directory also passed, but requires a second occupancy
invariant and extra per-slot storage. At 1M entities with three references,
median recovery was about 60 ms in both modes. Direct recovery reduced
peak process RSS by 55,724 KiB. Neither design makes a handle copyable.
Unlike Bevy's borrowed enumeration, retaining a reference across operations
requires explicit cleanup and can fail on quota.

See the [contract](../architecture/ECS-ENTITY-REFERENCES.md) and
[verification](../testing/PHASE-2B-1A-VERIFICATION.md). Decide whether
the permit cost and live cursor behavior are acceptable before adoption.
No production change, app integration or migration follows from this proposal.
