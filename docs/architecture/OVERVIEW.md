# Headless architecture

The caller owns an App containing simulation state, typically a World, and a
separate Clock. Install plugins in dependency order, register systems, then
start once. Each frame consumes integer nanoseconds, invokes zero or more
fixed stages and runs one update. The example flushes commands during update,
propagates transforms after the frame and runs STOP once. Dropping the app
releases owned storage. No background runner or global world exists.

## Modules and dependencies

This table combines package ownership and dependency documentation. Names omit
the hemoforge_ prefix. Use blood pkg graph for actual manifests.

| Package | Direct dependencies | Responsibility |
|---|---|---|
| core | std | Shared typed errors with Show diagnostics, checked limits |
| math | Anomaly math | Pose and matrix construction |
| ecs | core | Generic world, schedules, messages and [opt-in identity](ECS-IDENTITY-LIFECYCLE.md) |
| app | core, ecs | Plugin installation and lifecycle |
| time | core | Real clock service, timers and manual simulation |
| transform | core, ecs, math, Anomaly math | Node rows and parent chains |
| hemoforge | app, core, time | Fixed and variable frame orchestration |

Dependencies point up the table. ECS consumers need no app, math or device
backend. Consumers naming math.Vec3 etc. declare math directly. The facade
has no transform dependency. Future rendering and audio should consume
snapshots through optional plugins. Keep input, assets and networking
behind validated resource boundaries. Parallel dispatch needs declared
read/write sets and conflict tests first.

## Clock and schedule contracts

Plugin IDs are u8. Dependencies must exist when installed. Duplicate IDs,
missing dependencies and registration after startup fail before initialization.
Initializers receive mutable state. Register systems separately. A schedule
accepts 1,024 noncapturing functions, serialized in insertion order per stage.
Stage 0 starts, 1 advances a fixed step, 2 updates, 3 through 254 are explicit
caller stages, 255 stops. Callbacks are infallible. Frame checks phase before
advancing time.

Time uses integer nanoseconds, 0–10000 permille scaling and a fractional
remainder. The maximum input delta and period are one hour. Pause preserves
carry and produces zero delta. A cap drops excess whole fixed ticks while
virtual elapsed time advances fully. UPDATE still runs while paused.
One-shot timers saturate. Repeating timers count all completions.
Real time uses std.sys.Clock. Use Clock.Test for service tests.

## Space and transforms

Right-handed, +Y up, camera forward −Z. Angles are radians. f32 column
vectors and column-major matrices use parent × translation × rotation × scale.
Pose normalizes rotations with identity fallback. Use try_normalize and
try_inverse for fallible math. Singular or nonfinite matrices can return None.
Use 1e-5 absolute tolerance near unit scale and scale tolerances for larger values.
Transform matrices preserve shear. Reparenting preserves local pose.
Call propagate after local edits or removal, before reading globals.
It walks ancestors iteratively for each row, O(sum of depths) time and O(1)
extra traversal space. A missing parent detaches the direct child. Deep chains
can be quadratic. Node requires a local pose throughout its lifetime.
