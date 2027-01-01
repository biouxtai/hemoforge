# Blood 0.0.29 observations

- A bare alias such as `priv type Scene = u64` is rejected with unsupported_type.
  Blood type declarations require a refinement. Spell the generic world type
  explicitly. Use Limit.check before converting runtime configuration.
- A generic edit callback capturing a local matrix and flag was rejected with
  view_escapes in propagation. Reducing the update to a helper with a borrowed
  payload still triggered the borrow diagnostic. World.apply passes a moved
  value into a move callback. The hierarchy tests exercise this path.
  This is an ownership constraint, with no confirmed compiler defect.
- Iterating mutably over a call expression raised invalid_place. Bind
  values_mut() locally before using for-in-mut. Stored fn values cannot capture.
- Native sanitizers skip VM-only deterministic task tests. Run ordinary
  tests too. The release skill version label lags the release, see BUILD.md.

When investigating a regression, capture blood --version, workspace pin,
minimal package, exact command and first diagnostic. Consult blood guide traps
and the matching upstream issue tracker before classifying compiler defects.
Never patch or silently update the compiler. Preserve a safe regression test.

Minimal reproduction verified with blood check in an isolated package named
borrow. The diagnostic says b borrows value at the closure. See related
[upstream issue 7244](https://github.com/anomalyco/blood/issues/7244) for
a similar symptom involving an explicit view field. It may have a different cause.

```blood
namespace borrow
pub struct Boxed<T> { pub data: T, pub flag: bool }
pub fn edit<T>(mut b: Boxed<T>, f: (mut Boxed<T>) -> ()) { f(mut b) }
pub fn update<T>(mut b: Boxed<T>, value: bool) {
    edit(mut b) { row => row.flag = value }
}
```

## Phase 2A compiler evidence

Blood 0.0.29 (#60aab0c7, vintage #0a10e4f8), release source
e81cbcb1b714fe58b5f7105029795fb684385674. From experiments/ecs-phase-2a
run `bash verify.sh` or inspect [probes](../../experiments/ecs-phase-2a/probes)
and [exact errors](../../experiments/ecs-phase-2a/results/diagnostics.txt).
Each negative source is loaded as reject/lib.blood and checked with
`blood --no-color check`. The verifier requires both failure and the saved
diagnostic. Changes on another compiler require investigation.

| Probe names | Observed constraint | Alternative and cost |
|---|---|---|
| nominal, unregistered, wrong_type | same_type compares nominal types. Generic A still cannot be returned as B. A missing path has no Select impl. | Typed paths avoid downcasts. No safe open-ended erased store was found in the pinned interfaces. A checked existential and recovery operation would change this tradeoff. |
| generic_method, bound | not_built_yet on a generic trait method. A bound on the trait type parameter triggered unsupported generic_trait at implementation. | Put types on a generic trait, bounds on the impl and use sites. See upstream [1532](https://github.com/anomalyco/blood/issues/1532) and [1957](https://github.com/anomalyco/blood/issues/1957). |
| overlap | Implementations distinguished only by trait argument collide on the same Self. | Dispatch on distinct Head and Tail types. Zero casts, longer path types. This demonstrates static specialization. It does not demonstrate overlapping blanket specialization. |
| trait_write, borrow_visit | Generic trait insertion and forwarding an optional payload field to a callback can report view_escapes despite Storable. | Move ownership outside trait dispatch. Swap only column descriptors, with no callbacks or early exits. Forward a borrowed value through a named helper. The non-Copy scan and query_escape tests cover the result. A more precise borrow rule might remove these workarounds. Related [4637](https://github.com/anomalyco/blood/issues/4637), no confirmed common cause. |
| layer, stored_service, unwired | A layer cannot capture a mutable borrow. A stored fn cannot carry ambient needs. Unprovided services are refused. | Compose providers lexically and pass state explicitly. No persistent effectful scheduler inferred. |
| escape | Arena scratch cannot leave provide. | Use scope-local temporary data only. Owned Vec and Map support persistent columns. |
| clone, linear, construct, seal | Linear world cloning and abandonment fail. Private handles and sealed cleanup block downstream fabrication. | Consume owners with defer. A production app storing this world must support linear state. |
| conflict, world_alias, borrow, invalidated, query_escape | Aliased mut arguments, live views over removal, structural mutation in a visitor and retaining its borrowed payload are rejected. | Disjoint fields or serialized calls. Queue typed changes outside the borrowed world. No unchecked mutable splitting. |
| runtime_id | std.rt.alloc_unique_id appears in discovery but is unbound in application source. | Use std.sync.next_unique_id only for the realm label and a checked linear serial for world issuance. The runtime label wraps. The application must scope handles to one issuer and runtime. A documented nonwrapping root identity facility would help. |

Discovery included blood guide language, ownership, effects, perf and testing,
pkg search for ECS, sparse, arena, identity, map and SoA facilities, and
blood map --sig / blood show for std.mem.same_type, std.sync.next_unique_id,
std.Map.replace, std.Vec.swap_remove, std.SoA and std.meta.derive_dispatch.
The latter explicitly declines generic targets. The standard SoA derive did
work for generic lab.Cell. Inspect it with `blood show --expanded lab.Cell`.
It generates private field vectors and operations for one declared record.
Plugin registration still uses explicit composition. The runtime trait-object
request [10126](https://github.com/anomalyco/blood/issues/10126) is background,
not evidence that every possible dynamic design has been ruled out.

## Phase 2B.1 · Retaining identity

The Phase 2A runtime_id workaround remains lab-only. On 0.0.29,
`blood show std.sync.next_unique_id` confirms wrapping fetch-add plus one.
Separate consumers can observe 1, 2, 3, 0, 1 in a two-bit analogue while
the two issuers see only 1. No counter check local to either can detect it.

`blood show std.tasks.CancelSource.new std.tasks.CancelSource.share std.tasks.CancelSource.token std.tasks.CancelSource.close std.tasks.CancelToken std.tasks.CANCEL_SOURCE_MAX_REFS`
shows a safe alternative with a bounded owning share and borrowed equality.
The [control](../../packages/hemoforge_ecs/identity_tests.blood) passes
native tests. Forcing the standalone control through the VM refused with
`host effects require native execution`. Token escape produces live_view.
This mechanism depends on pinned token equality and source lifetime semantics.
Prefer a dedicated safe shared-owner equality operation if one becomes available.
See [limits and ownership](../architecture/ECS-IDENTITY-LIFECYCLE.md).

## Phase 2B.1a · Bounded recovery

On 0.0.29 the two isolated designs passed. Shared.strong_count is an
observation, so admission needs an exclusive pool and a private permit
source. CancelSource.share alone has no recoverable application budget.
The [bound](../architecture/ECS-ENTITY-REFERENCES.md) includes owner cleanup.

In the disposable client, blood check initially rejected fallible timed
blocks with linear_not_consumed for std.perf.Span. Each span now has a
local errdefer and explicit normal end. A release build then reported
unbound_name for helpers defined in tests.blood because that file was
excluded from the executable. Shared fixture functions live in
scenarios.blood. The escaping reference probe reports view_escapes.
These observations concern ownership and build selection on the pin.
