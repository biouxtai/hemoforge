# HemoForge

These instructions apply throughout the repository. Preserve them during project setup.
If a task asks you to establish agent guidance, use this file as the baseline. Merge
missing guidance without replacing user decisions or weakening safety requirements.

HemoForge is an independent, modular game engine written in [Anomaly Blood](https://github.com/anomalyco/blood).
Use [Bevy](https://github.com/bevyengine/bevy) as the architectural and behavioral reference.
Design public APIs for human developers and coding agents alike.

## Resolve design tradeoffs in this order

1. Memory safety
2. Correctness
3. Idiomatic Blood
4. Modularity and extensibility
5. Behavioral compatibility with Bevy
6. Performance
7. Source-level similarity to Bevy

Higher priorities win. If two designs meet the same safety and correctness requirements,
choose the one that uses Blood most naturally. Record material tradeoffs and any observable
departure from Bevy. Never weaken a safety check to match upstream behavior or a benchmark.

## Start each task

- Read `README.md` and `docs/roadmap/STATUS.md` first. Resume from the latest HemoForge
  checkpoint in Mega Mind. Compare shared decisions with the current checkout and numbered
  architecture decision records (ADRs). Flag discrepancies before relying on stale guidance.
- Check `git status --short` and preserve user edits. Read applicable local instructions,
  relevant ADRs and `docs/compatibility/PORTING-MATRIX.md`. Follow `CONTRIBUTING.md` for
  extension and verification. During bootstrap, create missing project records as work begins.

## Reconcile the assignment before implementation

- At task start and after resuming, check the assigned prompt's assumptions against
  the current checkout, including uncommitted changes, tests and existing deliverables.
  Compare STATUS.md, relevant ADRs and the latest available Mega Mind checkpoint.
  Distinguish proposed decisions from accepted ones.
- Identify what is verified, what needs verification and what remains unfinished.
  If the prompt is stale, flag the mismatch and proceed with the remaining authorized
  work. Verify existing work before recreating it. Preserve original measurements
  and record new runs separately.
- Correct stale documentation within scope and record discrepancies at handoff.
  If a conflict affects scope, safety or approval, pause only the affected work
  and ask for clarification. Existing work never grants approval for the next phase.

## Rules across all packages

- Prefer native, idiomatic safe Blood. Rewrite Bevy modules when justified within scope.
  Inspect pinned Bevy behavior first. Use the official Anomaly Blood skill and check
  the pinned toolchain. Never upgrade silently. Keep Rust references separate.
- Keep the foundation free of project-authored unsafe operations, raw pointer manipulation,
  std.Unsafe, native callbacks and FFI, including experiments and generated code.
  Obtain explicit approval before introducing unsafe code or FFI. Validate ownership,
  handles, arithmetic and limits. Never weaken safety for speed or compatibility.
- Keep dependencies acyclic and the engine headless. Keep ECS independently usable.
  New plugin types must be possible without editing the engine or existing schemas.
  Treat the current fixed row layout as a baseline while evaluating alternatives.
- Preserve MIT OR Apache-2.0, provenance, attribution and approval requirements.
  Record material decisions in numbered ADRs. Do not push or publish without authorization.

## Select instructions before planning

Consult [the index](docs/ai/README.md) and the explicitly assigned prompt, if any.
Only execute authorized assignments. Never infer authorization from an index, a
historical prompt, a checkpoint or roadmap order. Stop at the assignment boundary.

Resolve instruction names below under docs/ai/instructions/ and workflow names
under docs/ai/workflows/ by appending .md. Read the union of all applicable rows
and any additional modules named in the assignment metadata.

| Work | Instructions | Workflows |
|---|---|---|
| Architecture, dependencies, public APIs | architecture | implementation for changes |
| Blood code, probes or generated code | blood, safety | implementation |
| ECS, components, resources or queries | ecs, safety | |
| Bevy behavior or adaptation | bevy-porting, licensing | |
| Benchmarks or optimization | performance | |
| Dependencies, licensing or attribution | licensing | |
| Research or prototypes | | research |
| Documentation or decision records | documentation | |
| Verification and handoff | testing, documentation | verification, checkpoint |

Before touching a package, read applicable ancestor and package AGENTS.md files,
even when starting at the repository root. Include affected packages discovered
during work. Resolve repository paths from the Git root. Local guidance may add
requirements. Never relax project protections without explicit user approval.

Read only relevant materials. Prefer targeted source and signature inspection.
Refresh applicable rules after context compaction. Report missing guidance and
continue independent work. Never trade correctness or verification for context savings.

## Finish the task

Follow CONTRIBUTING.md. Run check, lint, tests and the standalone headless demo.
Report exact failures, skips and unverified behavior. Update STATUS.md and checkpoint
in Mega Mind or record pending sync locally. Review these rules at major milestones.

## Phase review archives

At each phase or subphase start, reread this file and relevant guides from disk,
even in a continuing session. Record the starting revision and working-tree state,
including relevant untracked files. Use that baseline to distinguish phase changes
from pre-existing edits. If unavailable, disclose the gap.

At every phase or subphase handoff, including blocked or partial work, automatically
create a local review ZIP after verification and documentation updates. Use
`../hemoforge-reviews/HemoForge-<phase>-review-<UTC timestamp>.zip` relative to
the repository root. Use a unique filename and never overwrite an earlier review.

Build an explicit allowlist. Preserve repository-relative paths and include:

- The assignment, applicable instructions, STATUS, relevant ADRs, architecture,
  limitations, coverage and provenance records.
- Complete affected sources and relevant unchanged dependencies, public interfaces,
  manifests, pins, tests, fixtures, probes, consumers, experiments and run scripts.
  Include necessary untracked files. Summarize deletions and renames. Include a
  reviewed phase-only diff when a reliable baseline exists.
- Verification and benchmark reports, compact raw results and relevant sanitized
  diagnostics. Include exact commands, environment, failures, skips and repro steps.
- Archive-only REVIEW.md with scope, outcome, design rationale, risks, open decisions,
  approval boundary and omitted evidence. Include a manifest listing each payload
  path, byte count and SHA-256 digest, excluding the manifest itself.

Inspect selected files for secrets and unrelated content. Exclude credentials,
private memory or transcripts, local environment files, symlinks, Git internals,
build products, caches, nested archives and unrelated edits. Sanitize copies only.
Never automatically stage, commit, upload or publish the archive.

Reopen the ZIP, check integrity, safe unique paths and manifest hashes. Compare its
contents against the assignment deliverables and review dependencies. Report the
absolute path, size, file count, archive SHA-256 and omissions. If packaging fails,
report the failure and mark the review handoff incomplete. A ZIP never grants
approval to advance phases.
