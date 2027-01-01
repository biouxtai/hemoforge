# Safety

## Foundation requirements

The foundation must contain **zero HemoForge-authored unsafe operations, raw pointer
manipulation, `std.Unsafe` use, native callbacks or FFI boundaries**. This includes
generated engine code. Inventory transitive native dependencies separately.

- If a safe implementation appears blocked, try a different algorithm, data layout or
  native library. Reproduce compiler limitations in a minimal example. Record the version,
  evidence and alternatives in `docs/development/BLOOD-LIMITATIONS.md`. Continue unaffected work.
- Obtain explicit approval before introducing any project-authored unsafe code or FFI.
  Isolate any future approved exception behind a small safe API. Document ownership,
  validity, cleanup, threading, failure modes and tests. Never hide an exception in a dependency.
- Validate ownership, handles, bounds, arithmetic and allocation limits before use. Reject stale IDs
  even after slot reuse. Define safe behavior for generation exhaustion. Treat assets,
  plugins, serialized data and network input as untrusted.
- Compilation alone cannot establish memory safety. Test invalid operations and cleanup
  paths. Distinguish runtime checks from proofs and disclose unverified guarantees.
