# Roadmap and backlog

1. Review [Phase 2A](../architecture/ECS-STORAGE-ASSESSMENT.md) and
   [proposed ADR 0003](../decisions/0003-typed-composition.md). Phase 2B
   requires explicit approval. Limit its first change to opt-in identity and
   lifecycle checks alongside ADR 0001. Review the result before storage work.
2. Retain the deferred transform rewrite. Replace repeated ancestor walks in
   packages/hemoforge_transform/lib.blood with bounded, iterative parent-first
   propagation in linear time. Preserve orphan policy. Rerun the rotated,
   nonuniform middle-deletion regression in both dense orders, workspace checks
   and sanitizers. Compare against the [star and chain measurements](../testing/PHASE-2A-BENCHMARKS.md).
3. Extend multi-slot traces to simulation replay and fallible systems. Decide
   plugin cleanup, resource ownership, change tracking and command barriers.
   Profile realistic component densities. Validate access declarations before
   parallelism. Preserve a deterministic serial mode.
4. Add validated asset and scene boundaries, reflection and input as optional
   modules. Keep simulation independent of native devices.
5. Evaluate rendering, windowing, audio, UI, animation, physics, networking,
   editor, WebAssembly, modding and dynamic plugins separately. Require
   platform trust reviews before native integration.
