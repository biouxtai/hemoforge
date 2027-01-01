# Verification

## Verify and hand off

- Run focused tests while editing. Before handoff, follow `CONTRIBUTING.md` to run
  `blood check`, `blood lint` and `blood test`. Check the whole workspace for shared API changes.
  Build the standalone headless demo with `blood build` and run the resulting executable
  outside the test harness. Verify its output and exit status. If a target is missing or
  a check fails, report the exact command or missing prerequisite and what remains unverified.

Record the baseline before comparing changes. Verify affected packages in isolation
where supported. Capture exit status and compare demo results. For documentation
changes, also validate relative links, routing targets and assignment metadata.
