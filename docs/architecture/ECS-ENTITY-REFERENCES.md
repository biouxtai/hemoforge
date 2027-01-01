# Entity references and live-entity recovery · Phase 2B.1a

**Research only.** [Proposed ADR 0005](../decisions/0005-reference-recovery.md)
recommends direct reacquisition for API review. The production diff is empty.
ADR 0001 still governs existing storage. ADRs 0003 and 0004 remain proposed.

## The missing operation

The [downstream characterization](../../experiments/ecs-phase-2b-1a/client/baseline_tests.blood)
uses the unchanged Phase 2B.1 API. Releasing a sole handle leaves one live
birth in a capacity-one world. In the two-slot case, a foreign commit and
a cancellation both consume their pending targets. Two births survive.
Another spawn returns Full in each case. The owner can read len and label,
use any remaining handles or close the whole world. It has no public way
to recover a lost handle. This is a reachability gap. Both command paths
are test fixtures. The observations give no evidence of an allocator leak
or a defect in a production queue.

Bevy v0.20.1 World::get_entity checks lookup and World::iter_entities
borrows the world to enumerate live entities including resource entities.
The experiment separates enumeration from retained references, validates
the world at use, and has no resource entities. Calling remove needs
exclusive world access. Releasing any reference leaves entity lifetime
under world control.

## Two implementations with the same consumer

[setup.sh](../../experiments/ecs-phase-2b-1a/setup.sh) installs
[references.blood](../../experiments/ecs-phase-2b-1a/references.blood)
as one additional file in a disposable copy of the identity namespace.
This is the complete additive patch. Only code inside that namespace can
construct a validated Handle. The client is a distinct package. Pool owns
a private original World. The original issuer can finish immediately.
Both modes use label 3 to force collisions. The per-birth tag is observable
test data for lookup checksums and model comparison. It never selects an
entity and can repeat freely.

| Operation | Canonical directory | Direct reacquisition |
|---|---|---|
| Insert | Keep the spawned linear Handle in a private optional vector entry. | Release that Handle immediately. The world retains live state. |
| Recover or retain | Share from the canonical entry only after checking a live slot. | Share from the world's live owner and take the current generation from its checked slot. |
| Remove | Validate with the existing despawn and dispose of the canonical entry. | Use the same despawn. No directory maintenance. |
| Shutdown | Drain entries, release permit owner and close world. | Empty directory, release permit owner and close world. |

The directory adds a second structure whose occupancy must track the slots.
Its cost buys an existing canonical handle for each live entity. Both designs
still need access to private identity state for bounded independent sharing.
The second design avoids that extra invariant. [Measurements](../testing/PHASE-2B-1A-VERIFICATION.md)
show lower insert and shutdown costs at 1M with direct recovery. Recovery
itself varies by workload.

## Consumer and authority

Run `bash experiments/ecs-phase-2b-1a/verify.sh` from the root. The
[scenarios](../../experiments/ecs-phase-2b-1a/client/scenarios.blood)
exercise both modes, including cameras, targeting and deferred work.
This example fits in that consumer namespace.

```blood
test "recover after loss" {
    let p = fresh(false,1,1)?
    defer hemoforge_ecs.identity.shutdown(move p)
    p.insert(7)?
    hemoforge_ecs.identity.drop_ref(first(mut p)?)
    let walk = hemoforge_ecs.identity.scan()
    let .Some(r) = p.recover(mut walk)? else { fail hemoforge_ecs.identity.Fault.Invalid }
    defer hemoforge_ecs.identity.drop_ref(move r)
    assert p.read(r)? == 7
    p.remove(r)?
}
```

Scan holds a private traversal offset. read_next visits live data without
acquiring permits. recover returns an owned Reference and advances only on
success. End returns None. A scan borrows the pool only for one call. A
returned reference can be lent to remove after that call ends. retain
validates an existing reference before issuing another. read and remove
recheck owner, bounds, liveness and generation. Foreign and Stale leave the
world unchanged. Pending commands move one reference, validate at commit
and release it on either outcome. Cancellation only releases the reference.

remove_next performs an immediate destructive traversal with exclusive owner
access even under saturation. It selects the next **currently live** birth.
A scan is a position, never a deferred target or snapshot. Reuse behind
the cursor is skipped and insertions ahead can be seen. Restart a scan to
enumerate all current births after edits. A caller that needs to act on a
specific earlier observation must retain and revalidate a reference. A scan
alone cannot confer access to any world. Runtime references do not represent
persistent, network or replay identities.

## Bound and failure behavior

Let C be capacity (1–1,000,000) and L the external limit (1–4,000,000).
Invalid L fails Invalid before issuance. Existing capacity, generation and
issuer limits remain unchanged. Full includes permanently retired slots.
The world owns one private Shared permit counter. Each linear reference
owns one share of it and one owning handle. Only exclusive pool operations
can increase the count. They test strong_count minus one against L before
acquiring either share. A release closes the target before returning the
permit. A concurrent release can only reduce demand. No other code can
increase this private count. At saturation acquire fails Exhausted without
advancing the scan. Releasing one reference allows retry.

- At most L external references exist per world across all generations,
  including commands, stale targets and temporary recovered references.
  A move changes custody without adding shares. The permit count is ≤ L + 1.
- One world root, at most C canonical entries and at most one exclusive
  internal temporary (spawn or destructive scan) give a conservative
  CancelSource bound of 1 + C + L + 1 ≤ 5,000,002. Direct mode omits C.
  In-progress acquisition occupies the available external allowance.
  Exclusive operations cannot overlap. Both bounds are below 2^62.
- Closing the pool leaves only outstanding references, whose release needs
  no world. No further acquisition from that source is possible. A fresh
  world has a distinct live cell even after issuer recreation. Retained
  stale references keep their original source alive. Generations retire
  at last and never wrap.

Trust the pinned compiler's sealing and linearity, allocator, reference
counts and borrowed token equality described in the [identity contract](ECS-IDENTITY-LIFECYCLE.md).
Allocation traps are outside typed failures. This serial prototype does
not establish a parallel access contract.

## Smallest proposed change

Keep existing Handle operations. Add an opaque scan, a bounded linear
reference, live traversal, checked retain and release, and owner removal
during traversal. Reuse validation and despawn through a borrowed target.
Keep the quota with the world. The proposed integrated implementation must
also count original handles that can survive independently. At most
1,000,000 × 4,294,967,295 original births plus L, one root and one temporary
remain below 2^62. The wrapper, mode flag, hardcoded label, tags and test
commands are experimental scaffolding. Review the limit, cursor semantics
and explicit cleanup before adopting any API. No migration is authorized.
