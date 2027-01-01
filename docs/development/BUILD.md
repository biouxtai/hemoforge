# Build on Linux

Verified on x86-64 Bazzite 45 with Clang 23.1.8. Use x86-64-v3, glibc 2.27+,
Clang 16+, linker and libc development files, Git, curl, tar and sha256sum.
On this host the compiler is already in the directory below. For a **new**
installation in an empty directory, use a subshell so failed checks stop extraction.

```sh
(
set -eu
d="$HOME/.local/share/hemoforge"
mkdir -p "$HOME/.local/share"
mkdir "$d"
cd "$d"
curl -fLSs https://github.com/anomalyco/blood/releases/download/v0.0.29/blood-0.0.29-linux-x86_64.tar.gz -o b.tgz
echo '9b79537d6096747979ea1d63d92a14aacd4a041ab8e1b4c6e8e74329ab421083  b.tgz' | sha256sum -c -
tar xzf b.tgz
)
```

Keep the archive layout including std-store. From the repository root run

```sh
export PATH="$HOME/.local/share/hemoforge:$PATH"
blood --version
blood pkg fetch
bash tools/verify.sh
```

The script checks the version, checks frozen dependencies, lints, bypasses
test verdict caching, builds the release binary and compares two display-free
runs to a fixed expected line. Individual commands are in the README.
The compiler owns .blood/ and outputs go in out/. No system package changes.
Use blood pkg graph to review dependency edges.

For Codex install the official skill if absent using the local skill-installer.

```sh
python3 "${CODEX_HOME:-$HOME/.codex}/skills/.system/skill-installer/scripts/install-skill-from-github.py" \
  --repo anomalyco/blood --ref e81cbcb1b714fe58b5f7105029795fb684385674 --path skills/blood
```

The release skill still labels examples 0.0.28. The dev copy labels them
0.0.29. Use the release revision, actual compiler help and guides. Do not
run the skill's older example installer. Review toolchain changes in a separate
branch, rerun all checks and explicitly update workspace.blood and package.lock.
