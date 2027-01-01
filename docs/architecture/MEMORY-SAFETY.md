# Safety review

Production inventory across packages and demo is zero authored raw pointer
operations, unsafe blocks, std.Unsafe dependencies, FFI declarations and native
callbacks. Scheduled functions are ordinary Blood values. No host capabilities
are needed for simulation. The demo requests Stdio. Real timers request Clock.

Rows, queues and resources have explicit owners. Views cannot be retained over
structural edits. The slot map checks generations before indexing. Its release
retires a slot on u32 generation wrap. World additionally rejects spawns after
4,294,967,294 lifetime successes, below the standard library slot sentinel.
Live row, pending command and message budgets are 1–1,000,000 each. Rejected
sends consume the supplied value. Drain transfers the batch. Producers must
handle backpressure. Counts do not bound bytes in caller-defined values.
Validate sizes and nesting before constructing them. Allocation failure,
arithmetic traps in client callbacks and compiler defects remain risks.

Trusted code includes Blood's pre-alpha ownership checker, std.SlotMap,
Vec, generated runtime, math SIMD intrinsics, Clang, loader and libc.
ldd on the Linux demo showed libc and the ELF loader plus the kernel vDSO.
Runtime internals have not been audited. Sanitizers and finite models supply
evidence for exercised paths only. Require explicit review and approval before
any project-owned unsafe or foreign boundary.
