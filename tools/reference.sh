#!/usr/bin/env bash
set -eu
base=${HF_HOME:-$HOME/.local/share/hemoforge}
test "$(git -C "$base/bevy" rev-parse HEAD)" = a0577b5c6a7b208719dd761c5c6a7a539e472a97
export PATH="$base/rust/bin:$PATH" CARGO_HOME="$base/cargo"
mkdir -p "$base/reference/src"
cp tools/reference.rs "$base/reference/src/main.rs"
cd "$base/reference"
cat >Cargo.toml <<'MANIFEST'
[package]
name="oracle"
version="0.1.0"
edition="2024"
[dependencies]
bevy_math={path="../bevy/crates/bevy_math",default-features=false,features=["std"]}
bevy_ecs={path="../bevy/crates/bevy_ecs",default-features=false,features=["std"]}
MANIFEST
cargo run --release
