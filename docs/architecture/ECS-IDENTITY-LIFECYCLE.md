# Phase 2B.1 · Identity and lifecycle

## Invariant

Each successful issue creates a fresh private Blood CancelSource. Each spawn
gives its sole linear handle one owning share. Only equal borrowed tokens from
these live owners authorize a slot check. A retained handle keeps the source
alive even after teardown, so allocator reuse cannot alias it. Neither a label,
an issuance number nor a runtime counter participates in equality. Within a
world each (slot, generation) is born at most once.

## Public API for review

Only [hemoforge_ecs.identity](../../packages/hemoforge_ecs/identity.blood)
is new. The existing Entity, World<R,S>, queues, facade and App do not
participate. Applications own the following linear values outside App.

| Operation | Contract |
|---|---|
| issuer(budget) → Issuer | Create a noncloneable authority. Successful issuances are numbered internally from 1 through budget inclusive, up to u64.MAX. Zero means none issued. |
| Issuer.issue(label, capacity, last = 4294967295) → World | Exclusive. Each success spends one lifetime issuance and creates an independent source. label is arbitrary u64 metadata. |
| World.label(), World.len() → u64 | Borrow to read metadata or live count. |
| World.spawn() → Handle | Exclusive. Use the most recently freed slot first, otherwise append. Exactly one owning handle per birth. |
| World.validate(h) | Borrow both. Success means same source, in bounds, live and matching generation. |
| World.despawn(h) | Exclusive world, borrowed handle. Revalidate, then increment generation and recycle or permanently retire. |
| release(move h) | Consume the handle. The entity stays live until despawn or teardown. Losing the last usable handle makes it unreachable. |
| close(move w) | Consume the world, including live slots and free list. Outstanding handles remain releasable and foreign everywhere else. |
| finish(move ids) | Consume the issuer. Worlds already issued remain usable. No refund or reset. |

Minimal downstream use, compiled in the [consumer](../../experiments/ecs-phase-2b-1/consumer/main.blood).

```blood
test "borrow without escape" {
    let ids = hemoforge_ecs.identity.issuer(1)?
    defer hemoforge_ecs.identity.finish(move ids)
    let w = ids.issue(3,1)?
    defer hemoforge_ecs.identity.close(move w)
    let h = w.spawn()?
    defer hemoforge_ecs.identity.release(move h)
    w.validate(h)?
    w.despawn(h)?
}
```

## Rejected operations

All arguments are u64 where numeric. The public Copy, Eq, Show enum Fault
has exactly these variants. A typed failure changes no state, consumes no
serial and leaves borrowed owners with the caller. Input checks precede the
budget check. An exhausted issuer remains exhausted even for a later valid request.

| Fault | Cause |
|---|---|
| Invalid | Zero budget, capacity outside 1–1,000,000 or last outside 1–4,294,967,295. |
| Exhausted | Successful issuance count already equals budget. |
| Full | No free slot and capacity reached, including retired slots. |
| Foreign | Different live source, checked before inspecting slots. |
| Stale | Out of bounds, dead or generation mismatch in the same world. |

Slots start at zero. Generation one is the first birth. Removing generation
last writes reserved zero and never puts the slot back on the free list.
Count is allocated minus free minus retired. Distinct slots enter the free
list once per removal and leave before becoming live. The capacity bounds
all three counts. The largest lifetime reference count, even retaining
every historical handle, is 1 + 1,000,000 × 4,294,967,295, below Blood's
2^62 CancelSource limit. There is no public share operation. Allocation
failure and runtime traps are outside the recoverable Fault contract.

## Why owners cannot mix

The pinned standard library creates a separate heap-pinned cancellation
cell per source. A share retains that same cell. Borrowed CancelToken
equality compares the sealed cell and parent fields. The comparison occurs
while both owners are live. Distinct live allocations cannot occupy the
same cell. No raw value is extracted, cached or round-tripped. No tasks,
cancellation or callbacks are involved. The compiler seals linear construction
and destructuring to the defining package and namespace. Neither source nor
token escapes. A caller can present another application's Handle but cannot
substitute its owner. Recreating all issuers with identical inputs works
even if another counter consumer took zero on wrap.

The guarantee covers safe values in one running program. Separate processes
or launches have no supported transfer path for these owners. No persistence,
FFI transfer, hot reload across runtimes or wire format is provided. Use
logical labels for replay and separate save/network identifiers. Trust Blood
ownership, allocator separation, token equality and reference counting at
the [pin](../compatibility/UPSTREAM.md). Reinspect those assumptions on
upgrade. A new allocation per world, atomic share/release and linear handle
storage are costs. The issuer controls issuance only. It cannot revoke worlds.

The [tests](../../packages/hemoforge_ecs/identity_tests.blood) move a target
and heap payload into a one-command harness. Commit calls despawn again,
including after reuse. Cancellation and failed commit dispose of the moved
payload and handle, including after shutdown. A caller needing later access
must retain ownership and lend the handle instead. No production queue
changes. The existing App requires Discard and cannot store these owners
directly. Review handle ergonomics and cleanup before any integration.
See [verification](../testing/PHASE-2B-1-VERIFICATION.md) and
[proposed ADR 0004](../decisions/0004-live-world-identity.md).
