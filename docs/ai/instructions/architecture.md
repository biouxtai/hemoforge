# Architecture

## Keep the engine modular

- Give each package one clear responsibility and a small documented public API.
  Keep dependencies explicit and acyclic. Use the pinned Blood workspace conventions.
- Keep `hemoforge_core` limited to genuinely shared primitives. The `hemoforge` facade
  composes selected packages. Lower-level packages must never depend on the facade.
- Keep `hemoforge_ecs` independently usable. Headless applications must run without a
  display, GPU, audio device or windowing dependency. Keep platform services replaceable.
- Give each application explicit ownership of its worlds and resources. Avoid mutable
  globals. Plugins must declare ordering needs and have predictable initialization and cleanup.
- Keep math independent of the ECS. Put hierarchy propagation in the transform package.
  Provide a manually advanced clock for repeatable simulation and fixed-step tests.

## Architectural evolution

Revisit existing designs when a safer, more idiomatic or more extensible solution
becomes available. A passing prototype establishes a behavioral baseline. Its layout
does not bind future implementations. Address foundational limitations before more
packages depend on them.

For foundational replacements within the authorized scope, preserve behavioral tests,
establish reproducible baselines, document intentional changes and assess migration
costs for downstream consumers. Record the decision in a numbered ADR and explicitly
identify any ADR it supersedes. Keep prior decisions available as history. After a
verified migration, retire obsolete implementations unless they serve a documented
testing, reference or specialized purpose. Preserve user edits throughout.

## Foundation milestone

Until the roadmap advances, prioritize core, math, ECS, app, time, transforms and the
public facade. Defer rendering, windowing, audio, asset pipelines and editor work.
Implement working increments with tests. Do not create empty packages to imply coverage.

1. Prototype generic storage, registration, disjoint access and safe relocation. Compare
   two safe storage strategies where practical before committing to an ECS layout.
2. Support user-defined components without engine edits. Implement generational entities,
   component operations, filtered queries, resources, messages and deferred structural changes.
   Document any compile-time registration constraints.
3. Begin with deterministic single-threaded scheduling. Reject or serialize conflicting
   access. Validate declared access and ordering before enabling parallel execution.
4. Demonstrate a headless app with plugins, fixed-step movement, hierarchy propagation,
   messages, deferred destruction and clean shutdown. Compare repeated runs with identical inputs.
