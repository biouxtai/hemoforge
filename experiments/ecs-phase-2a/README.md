# Phase 2A laboratory

From the repository root after [Blood setup](../../docs/development/BUILD.md)

```sh
export PATH="$HOME/.local/share/hemoforge:$PATH"
cd experiments/ecs-phase-2a
bash verify.sh
blood --frozen build consumer.main --release -o out/consumer
./out/consumer
python3 bench.py
bash bevy-tests.sh
```

The pinned workspace includes only `pkgs/*`. For the standalone fixture only
Blood and a linker are needed. Create `out` with `mkdir -p out` if skipping
verification. The expected output is four identical `joined=12` lines.
The last two commands are separate, optional measurements and upstream checks.
See [verification](../../docs/testing/PHASE-2A-VERIFICATION.md) and
[benchmarks](../../docs/testing/PHASE-2A-BENCHMARKS.md) for prerequisites.

- `pkgs/lab` owns IDs, storage, selection, typed commands and lifecycle tests.
  Inspect `blood map --sig 'lab.*'` and `blood show --expanded lab.Cell`.
- `reserve` and `sun` are independent. `consumer` supplies their paths and
  explicit call order. [third.patch](third.patch) includes all changes to add
  `eclipse`. The working tree already includes it. The verifier removes it
  in a scratch copy, builds two plugins, applies it, checks hashes and rebuilds.
- `control` provides positive compiler cases. The intentionally invalid sources
  under `probes` are compiled one at a time by `bash probes.sh`. The verifier
  compares their full output against [diagnostics](results/diagnostics.txt).
- `meter` and `runlab` measure the experimental stores. `bench/setup.sh`
  constructs a separate comparison workspace in ignored `out/base` with copies
  of baseline packages and the original math lock. `bench/rows` and
  `bench/trees` live only there at build time.
- `bench.py` overwrites the three result CSVs. Keep raw compiler output and
  binaries out of source control. `bevy-tests.sh` tests a temporary archive
  of the pinned reference outside this tree. It requires the reference
  checkout, Cargo, rustc and access to the Cargo dependency cache or registry.

The [assessment](../../docs/architecture/ECS-STORAGE-ASSESSMENT.md) describes
the application-lifetime assumption, experimental APIs and proposed review gate.
