# Implementation provenance

Revisions and repository links are in [UPSTREAM](UPSTREAM.md). Paths below are relative to those revisions.

| Origin and attribution | Destination | Classification and obligations |
|---|---|---|
| Bevy project, crates/bevy_ecs/src/{entity/mod,storage/sparse_set,schedule/schedule,world/mod}.rs and examples/ecs/ecs_guide.rs | packages/hemoforge_ecs, tests/probe | Architectural reference, independent Blood implementation and tests |
| Bevy project, crates/bevy_app/src/app.rs, bevy_time/src/fixed.rs (including test_expend), bevy_transform/src/systems.rs and bevy_math/src/lib.rs under crates | app, time, transform, math, facade and demo | Architectural reference and behavioral fixtures, independent code |
| Bevy project, crates/bevy_math and crates/bevy_ecs | tools/reference.rs | External reference-only linkage. Do not redistribute its output without checking its full dependency notices |
| Bevy LICENSE-MIT | LICENSE-MIT | Verbatim license template, upstream includes no named copyright line. Keep permission text |
| Original repository LICENSE | LICENSE-APACHE | Verbatim copy, original retained |
| Anomaly, pkg/math, std/slot_map.blood and compiler runtime | locked dependency and standard library | External dependency. MIT and applicable upstream notices in THIRD-PARTY-NOTICES.md |
| Anomaly release LICENSE, THIRD-PARTY-NOTICES.md, UNICODE-LICENSE.txt | docs/compatibility/blood | Unmodified notices retained |

Bevy's root terms are MIT OR Apache-2.0. No engine source, test bodies or assets were
translated or vendored. Do not infer licensing for other files from the root terms.
Check individual headers, asset terms and dependencies before reuse. Record origin,
commit, author notice, destination, adaptation, changes and obligations here.

## Phase 2A

The [same pins](UPSTREAM.md) apply. The Bevy project is the architectural
and behavioral reference under MIT OR Apache-2.0. Additional paths under
crates/bevy_ecs/src are component/{info,register}.rs, world/{identifier,command_queue}.rs,
storage/table/mod.rs, query/access.rs, system/commands/mod.rs and lib.rs.
See the [path-to-behavior table](../architecture/ECS-STORAGE-ASSESSMENT.md).
The laboratory, plugin fixtures, model, benchmarks and orphan regression are
independent implementations. No Bevy code or assets are copied into the tree.
bevy-tests.sh runs existing upstream tests on a disposable external archive.
Test-only registry dependencies remain outside HemoForge.

Anomaly Blood std/{mem,vec,soa}.blood, std/map/writes.blood and
std/sync/atomic.blood supply standard operations and generated column support.
The existing Anomaly MIT notice and release notices apply. Generated expansions
are inspected locally and excluded from version control. No new production
dependency, native library, copied test body or licensing exception.

## Phase 2B.1

At the same pins, Bevy crates/bevy_ecs/src/world/identifier.rs,
entity/mod.rs and world/command_queue.rs informed issuance, generation
and apply/drop behavior. Blood std/sync/atomic.blood and std/tasks.blood
were inspected for counter wrap, CancelSource lifetime and CancelToken
equality. The identity namespace, fixture and tests are independent Blood
code under MIT OR Apache-2.0. Existing notices apply. No copied upstream
implementation, new dependency or native interface.

## Phase 2B.1a

At the existing pins, Bevy crates/bevy_ecs/src/world/mod.rs informed
get_entity and iter_entities behavior. Blood std/tasks.blood,
std/sync/shared.blood, std/vec.blood and std/perf.blood supply token,
permit, linear vector and measurement operations. The recovery experiment
is independent MIT OR Apache-2.0 code. Setup copies HemoForge core and
ECS into a temporary workspace. No new dependency, copied upstream code
or change to notices.
