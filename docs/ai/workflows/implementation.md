# Implementation

1. Identify public contracts, affected packages, dependencies and ownership boundaries.
2. Establish the current behavior with a focused test. Record pre-existing failures.
3. Implement the smallest coherent change inside the authorized scope. In a research
   assignment this applies only to authorized probes, experiments and tests.
4. Exercise error paths and cleanup. Review the diff for unintended dependencies,
   generated files and unrelated edits. Follow verification and checkpoint guidance.
