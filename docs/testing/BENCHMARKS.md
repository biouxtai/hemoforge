# Baseline • 2026-12-31

See [Phase 2A benchmarks](PHASE-2A-BENCHMARKS.md) for the separate twelve-type
workload and bounded star and chain timings.

Bazzite 45.20261205 x86-64, kernel 7.3.6-ogc4.1.fc45.x86_64,
Ryzen 7 9800X3D, eight visible threads, 123 GiB RAM. Blood 0.0.29,
Clang 23.1.8. No additional optimization switches. Run from the root with
Python 3 and GNU time. The Python harness handles process timing, RSS and
statistics. All engine workloads run in Blood.

```sh
python3 tools/bench.py dev
python3 tools/bench.py release
bash tools/reference.sh
```

[Dev](dev.txt) and [release](release.txt) record one warm-up excluded,
five measured repetitions, median and [min,max]. Each process runs 1k, 10k,
100k and 1M rows in ascending order. Internal times use std.perf.now_ns.
Outer process times include GNU time and launch costs. RSS is process peak
in KiB across all sizes and allocations, including retained storage. Headless
measures startup through exit. Build measures unchanged incremental compilation
with warm caches. Tests disable verdict caching and use the default test profile
in both runs. No CPU isolation or thresholds.

Each Item has an initially absent integer and an even-index flag. Columns
measure row spawn, optional field insertion, presence count, presence plus
even count, incrementing even rows, clearing the field, enqueueing all IDs,
destroying them at flush, N calls of one serial increment system, one
propagation of a star with N nodes, and plain Vec construction. The last
sample lacks stable IDs. Operations exclude explicit validation time.
Compilers can vectorize or eliminate redundant work. A star does not cover
deep chains.

At 1M rows release medians were 5.908 ms spawn, 0.235 ms paired count,
1.212 ms destruction and 40.767 ms propagation. Whole workload peak RSS
median was 198984 KiB. Headless process median was 0.599 ms, warm build
11.899 ms and uncached tests 765.785 ms.

[Bevy reference](bevy.txt) records N, spawn, insertion into Item.a and paired
count in ns for rustc/Cargo 1.101.0 release. Discard the first group of four.
At 1M the five medians [range] in ms were 25.173 [24.330,26.989],
0.625 [0.578,0.669] and 0.265 [0.244,0.437]. This models the same fields
inside one Bevy component. Bevy performs other metadata and change tracking
work. Allocation, process warm-up and compilers differ. These figures cannot
establish a general engine speed ranking.
