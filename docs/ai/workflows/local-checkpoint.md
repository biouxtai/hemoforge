# Local Git checkpoint before Phase 2B.2a

This workflow applies only when the user expressly authorizes a local commit.
The authorization here covers one pre-implementation snapshot of HemoForge
through Phase 2B.1a. It expires after that checkpoint. Never push to any remote,
publish, sync a branch, create a pull request or trigger an external release.

1. Before editing repository files, inspect the root, branch, full HEAD, history,
   staged and unstaged diffs, untracked files and applicable hooks. Check for an
   existing checkpoint on resume. Capture the initial state outside the tree.
   Do not run a hook or tool that would push or upload. Do not bypass required
   hooks, change Git configuration or invent an author identity.
2. Review the actual working tree. The earlier review reported an almost empty
   HEAD with most engine files untracked. Include project-owned code, package
   manifests, pins, locks, tools, examples, tests, reference fixtures, licenses,
   notices, documentation, reviewed experiments and intentional compact evidence
   through 2B.1a. Include the modular guidance and review archive rules. Inspect
   candidate paths and contents for private material, unrelated edits and large
   generated files. Preserve the pre-existing user README edits outside this
   commit. Leave unrelated staged changes staged and unrelated files untouched.
3. Exclude these incoming 2B.2a prompt, workflow and instruction files, previous
   review ZIPs, loose downloads, caches, builds, credentials, private memory,
   unrelated assets and scratch output. Do not blanket-stage, clean, reset, stash,
   amend, rewrite history or discard edits. Use reviewed explicit paths. For a
   mixed index use a path-limited commit or isolated index with a verified plan
   to preserve the user's index. Never sweep unrelated staged changes into HEAD.
   Exclude mixed-purpose hunks without modifying the user's working files.
4. Inspect the exact proposed snapshot and run whitespace and secret checks.
   In a temporary export of that snapshot, verify the engine and 2B.1a sources,
   including untracked-at-intake files, are present. Check baseline behavior
   using the pinned setup. Record pre-existing failures separately. Do not fix
   them inside the checkpoint. If material inputs are missing, correct selection.
5. Make one local commit with the suggested subject
   `Checkpoint HemoForge through Phase 2B.1a before identity integration`.
   Verify its parent, full hash, file list and tree against the reviewed snapshot.
   Confirm previously unrelated edits and staging remain intact. Record any
   exclusions, baseline test outcomes and the checkpoint hash in the later report.
6. On resume reuse the verified checkpoint. Never make a duplicate or empty commit.
   If the desired tree is already committed, identify the equivalent revision and
   report that exception. If the required checkpoint cannot safely be established,
   stop before implementation, preserve the checkout and report the specific blocker.
   Do not confuse a memory checkpoint or an archive with the Git checkpoint.

Leave all Phase 2B.2a changes unstaged and uncommitted for review.
