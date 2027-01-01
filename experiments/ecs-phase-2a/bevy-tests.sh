#!/usr/bin/env bash
# Keep Cargo.lock, targets and all writes outside the read-only reference tree.
set -euo pipefail
base=${HF_HOME:-$HOME/.local/share/hemoforge}
rev=a0577b5c6a7b208719dd761c5c6a7a539e472a97
test "$(git -C "$base/bevy" rev-parse HEAD)" = "$rev"
export PATH="$base/rust/bin:$PATH" CARGO_HOME="$base/cargo"
dir=$(mktemp -d "$base/phase2a.XXXXXX")
trap 'rm -rf "$dir"' EXIT
git -C "$base/bevy" archive "$rev" | tar -x -C "$dir"
cd "$dir"
cargo test -p bevy_ecs --lib -- \
    query_filter_with_sparse query_get_works_across_sparse_removal \
    sparse_set_add_remove_many changed_trackers_sparse init_resource_does_not_overwrite \
    test_command_queue_inner_drop read_all_access_conflicts queue_register_component_toctou
