# Verification

For the isolated ECS experiments, compiler probes, plugin replay and
middle-ancestor regression see [Phase 2A verification](PHASE-2A-VERIFICATION.md).

Run bash tools/verify.sh after setup. The script compares complete stdout
including the newline. Four 15 ms frames at 10 ms per tick give six ticks.
One initial unit of child translation plus six units of velocity per simulation
sequence plus one unit from the parent gives x = 8. One startup message and six
movement messages reach the consumer. Destruction leaves two rows.

Use BLOOD_NO_VERDICT_CACHE=1 blood test hemoforge_ecs for focused tests.
The bounded model runs all 4^7 traces over spawn, remove, queue and flush.
Invalid model actions idle except a full spawn which must fail. The independent
oracle tracks birth serials. This covers one live slot and one queued command,
with no general proof. The relocation probe grows 10,000 pairs. The math
property checks 99 rotations. The million-row benchmark checks counts and
consistency. Regression names and gaps are in the porting matrix.

Reference checks use bash tools/reference.sh and independent assertions in
both languages on the same fixtures. The Rust process tests Bevy entity
recycling, cross product, scale/translation, inverse and rotation. Time
overstep matches the pinned source test by inspection. No broad API equivalence
is implied. See STATUS for sanitizer exclusions.
