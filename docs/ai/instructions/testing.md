# Testing

- Test public APIs, negative cases and invariants. Cover stale handles, component relocation,
  query membership, conflicting access, deferred mutations, hierarchy cycles and shutdown.
  Use property tests and finite-state models where useful. Compare observable results against
  independent fixtures or pinned Bevy programs. Explain intentional differences.

Run positive controls alongside expected failures. Check the actual diagnostic or
error variant. Compare repeated runs with identical inputs and record relevant seeds.
Keep isolated prototype checks separate from workspace coverage.
