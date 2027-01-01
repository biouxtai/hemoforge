# Blood

- For Blood development, use the official `blood` skill from Anomaly's `skills/blood/SKILL.md`.
  Read it and the relevant references for the pinned toolchain. If missing, locate or retrieve
  the matching official revision. If unavailable, report the gap and continue independent work.
- Verify `blood --version` against the project pin. During bootstrap, select a working release,
  pin it using its supported mechanism and document setup in `docs/development/BUILD.md`.
  Never silently change the pin. Prefer user-local or isolated tools on Bazzite Linux.
- Check the pinned compiler's help, `blood map --sig`, `blood show`, `blood guide` and
  `blood pkg search` before inventing helpers or assuming an API exists. Verify syntax
  with a small compiling example when the documentation is ambiguous.
- Express access with Blood's borrowing, views, exclusive mutation and explicit moves.
  Design storage around ownership. Avoid cloning solely to appease the checker.
- Use typed failures for recoverable errors, refined types for validated values and
  typed services for replaceable dependencies such as clocks, files and randomness.
  Validate external data at entry. Keep ordinary pure functions simple.
- Use Blood derives or compile-time generation where they remove repetition. Prefer
  straightforward functions and data over replicas of Rust traits, lifetimes, macros,
  executors or unsafe storage tricks. Use structured concurrency where appropriate.

## Blood-native architecture

Investigate Blood's own language and library facilities before carrying over a Rust
design constraint. Consider generics, ownership, effects, handlers, regions,
specialization and compile-time generation where relevant. Verify support on the
pinned compiler with small runnable probes and negative cases. Distinguish documented
features from observed behavior and measure performance separately.

When an essential capability appears unavailable, minimize the example, consult
official documentation and packages, and try alternative safe designs. Record the
compiler revision, commands, diagnostics, alternatives, tradeoffs and the capability
needed to remove the limitation. Distinguish a compiler issue from an unsupported
feature or an unresolved experiment. Keep the architectural goal visible even when
the current toolchain requires a workaround.
