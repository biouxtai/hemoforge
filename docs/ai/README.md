# HemoForge agent documentation

Start with the [root instructions](../../AGENTS.md). Use this index for navigation.
Read the assigned prompt and relevant guides only. A listed assignment is never
self-starting. Check [current status](../roadmap/STATUS.md) in the checkout.

## Assignments

- [Phase 2A — ECS research and prototypes](prompts/phase-02a-ecs-research.md)
- [Phase 2B.1 — World identity and lifecycle](prompts/phase-02b-1-identity-lifecycle.md)
- [Phase 2B.1a — Entity references and recovery](prompts/phase-02b-1a-entity-references.md)
- [Assignment template](templates/assignment.md)

The Phase 2A file here replaces the loose HemoForge-Phase-2A.md prompt. Use this
path for future assignments. Compare local edits before retiring any older copy.
The production ECS migration requires a separate decision.

## Reading the metadata

Resolve instruction and workflow names through the lists below. Package names
refer to `packages/<name>/AGENTS.md` at the repository root. Paths in assignment
text are repository-relative. Apply additional routing rules as scope expands.
Treat production_changes set to false as a prohibition on production edits.

## Instructions

- [architecture](instructions/architecture.md)
- [blood](instructions/blood.md)
- [safety](instructions/safety.md)
- [ecs](instructions/ecs.md)
- [ecs-identity](instructions/ecs-identity.md)
- [bevy-porting](instructions/bevy-porting.md)
- [licensing](instructions/licensing.md)
- [performance](instructions/performance.md)
- [testing](instructions/testing.md)
- [documentation](instructions/documentation.md)

## Workflows

- [research](workflows/research.md)
- [implementation](workflows/implementation.md)
- [verification](workflows/verification.md)
- [checkpoint](workflows/checkpoint.md)

## Package guides

- [hemoforge_core](../../packages/hemoforge_core/AGENTS.md)
- [hemoforge_ecs](../../packages/hemoforge_ecs/AGENTS.md)
- [hemoforge_app](../../packages/hemoforge_app/AGENTS.md)
- [hemoforge_math](../../packages/hemoforge_math/AGENTS.md)
- [hemoforge_time](../../packages/hemoforge_time/AGENTS.md)
- [hemoforge_transform](../../packages/hemoforge_transform/AGENTS.md)
- [hemoforge](../../packages/hemoforge/AGENTS.md)
