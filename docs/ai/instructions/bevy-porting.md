# Bevy porting

- Pin a stable Bevy tag and full commit SHA in `docs/compatibility/UPSTREAM.md` before porting.
  Keep the reference checkout separate and read-only. Before implementing each subsystem,
  inspect its behavior in the pinned Bevy source, tests, examples and documentation.

## Port behavior using safe, idiomatic Blood

For each subsystem, identify its public behavior, invariants, edge cases and consumers.
Write acceptance tests around those requirements. Then select the simplest safe Blood
design that satisfies them. **Rewrite an entire Bevy module when that produces a safer
or more idiomatic Blood implementation.** Routine rewrites within scope need no special
approval. Preserve existing HemoForge public contracts unless a change is justified and documented.

- Keep production code native to safe Blood and the engine usable headlessly. Isolate Rust reference programs
  and comparison benchmarks from production builds. Never wrap Bevy to fill a missing
  subsystem. Document external native dependencies and their trust boundaries.
