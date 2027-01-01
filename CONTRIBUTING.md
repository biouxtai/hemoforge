# Contributing

Contributions follow MIT OR Apache-2.0 unless explicitly documented. Preserve
notices and identify external material. See [setup](docs/development/BUILD.md)
and [standards](docs/development/BLOOD-GUIDELINES.md).

- Discover code using blood map --sig 'hemoforge_ecs.*' and blood show hemoforge_ecs.World.spawn. Search packages and std before introducing utilities.
- Add a library under packages with blood new --lib, use an explicit namespace and declare local Dep entries. The workspace glob includes it. Confirm edges with blood pkg graph. Document ownership in docs/architecture/OVERVIEW.md.
- Add an optional component field to your row. Use Some for insertion or replacement and None for removal inside World.edit. Use apply with a moved payload for generic writes. See packages/hemoforge_ecs/model_tests.blood.
- Add a noncapturing system taking mutable application state. Register it before start with App.add. Equal stages follow registration order. For a plugin choose a unique u8 ID, install dependencies first, initialize resources with App.install and register its systems and STOP cleanup. See examples/headless.
- Add Blood test blocks beside code. Include a failing input, an invariant and an independent expected result. Reproduce compiler diagnostics with blood --json check in a tiny isolated package. Record version, command and workaround in docs/development/BLOOD-LIMITATIONS.md.
- Run bash tools/verify.sh, blood test --asan and blood test --ubsan. Run python3 tools/bench.py release for performance work. See docs/testing for profiles. Compare against bash tools/reference.sh using docs/compatibility/UPSTREAM.md.
- Record significant decisions in docs/decisions/NNNN-name.md with context, alternatives, evidence and consequences. Update scope, tests, status and provenance. No unsafe code or FFI without prior approval.
