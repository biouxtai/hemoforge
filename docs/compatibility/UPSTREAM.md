# Reproduction pins

- [Anomaly Blood v0.0.29](https://github.com/anomalyco/blood/releases/tag/v0.0.29), e81cbcb1b714fe58b5f7105029795fb684385674. Linux compiler prints blood 0.0.29 (#60aab0c7, store vintage #0a10e4f8). The build identifier and Git revision are separate. Workspace pin plus package.lock resolve pure math 0.1.0 at this commit.
- [Bevy v0.20.1](https://github.com/bevyengine/bevy/tree/a0577b5c6a7b208719dd761c5c6a7a539e472a97), a0577b5c6a7b208719dd761c5c6a7a539e472a97. Selected from the stable GitHub release on 2026-12-31. The reference build uses bevy_ecs and bevy_math with std and default features off.

For a fresh reference directory only, run

```sh
base="$HOME/.local/share/hemoforge"
git clone --depth 1 --branch v0.20.1 https://github.com/bevyengine/bevy "$base/bevy"
test "$(git -C "$base/bevy" rev-parse HEAD)" = a0577b5c6a7b208719dd761c5c6a7a539e472a97
chmod -R a-w "$base/bevy"
bash tools/reference.sh
```

Optional reference prerequisites are Cargo and rustc 1.101.0. This host initially had neither on PATH.
Official x86_64-unknown-linux-gnu cargo, rustc and rust-std component archives
from static.rust-lang.org/dist/2026-12-24 were checked against the stable channel
manifest SHA-256 values and extracted under the base directory's rust/ tree.
The script uses that tree or PATH and writes dependencies, Cargo.lock and targets
outside this repository. Transitive Rust versions may vary on first resolution.
