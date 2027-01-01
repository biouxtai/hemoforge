# Phase 2A release benchmarks · 2026-12-31

The workload asks what it costs to support **twelve independently placed
component types**. The original foundation benchmark used one Item with two
fields. Keep its [pre-change rerun](../../experiments/ecs-phase-2a/results/foundation.txt)
separate. Its 1M spawn median was 5.561 ms and its star traversal was 40.754 ms.

## Reproduce

From the root with the [pinned setup](../development/BUILD.md) and locked math
package available, run

```sh
export PATH="$HOME/.local/share/hemoforge:$PATH"
python3 tools/bench.py release
cd experiments/ecs-phase-2a
python3 bench.py
```

Bazzite 45.20261205 x86-64, kernel 7.3.6-ogc4.1.fc45.x86_64, Ryzen 7 9800X3D,
8 visible threads, 123 GiB RAM. Anomaly Blood 0.0.29, build #60aab0c7,
Clang 23.1.8. All compared workloads use `blood --frozen build ... --release`
with the same compiler defaults and checks enabled. Python 3.15.2 and GNU time
orchestrate, validate, time process boundaries and summarize measurements.
No production engine logic is in Python. No CPU isolation, thresholds or
development-profile comparisons.

- [operations.csv](../../experiments/ecs-phase-2a/results/operations.csv) has
  864 phase summaries. Times in ns are medians and minima/maxima for five
  fresh processes after one excluded full validation run per case. The
  order rotates each repetition. Inputs are 1k, 10k, 100k and 1M entities.
  Blood `std.perf.Span` measures elapsed time, heap allocation count,
  cumulative bytes, buffer copies and hardware cache misses. A blank cache
  field denotes unavailable. Counters returned values here. Spans include
  instrumentation overhead. Sub-microsecond samples are especially noisy.
- [process.csv](../../experiments/ecs-phase-2a/results/process.csv) records
  end-to-end ns and GNU time peak KiB, including launch, clock setup, ID lists,
  diagnostics, validation, allocator capacity and destruction. Each child has
  a 2 GiB address-space bound and 45-second timeout. Heap bytes include
  reallocations. Neither measure isolates retained component bytes. Prototypes
  carry larger handles and per-cell ticks. The row world carries a single revision.
- [build.csv](../../experiments/ecs-phase-2a/results/build.csv) records binary
  bytes and five build invocations per condition. Each entry was built once
  before sampling. Rebuild deletes the executable and sets BLOOD_OBJ_CACHE=0.
  The compiler store and system caches stay warm. This is a rebuild proxy.
  The unchanged build allows the normal caches.

## Equivalent inputs and observable work

Slot i uses j = (i + 37) mod 256. Dense has A and B everywhere. Sparse has
A when j mod 64 = 0 and B when j < 64. A stores i+1 and B stores i+2.
Ten other nominal types each store i at j = 0. Thus sparse A is the join
driver with 15,625 matches at 1M. Cold writes total 39,060. This is a
regular deterministic pattern with offset 37. No random sampling in timings.

1. Spawn empty entities and retain every ID. Insert A and B, then the ten
   rare types. Verify their values before queries. Rows reserve inline space
   at spawn. The other stores grow on first use.
2. Sum A, sum A+B on the intersection, then require B divisible by three.
   Churn removes and reinserts A with i+2 where i is divisible by three.
   Sum the old values and recheck all A afterward. Changes count successful
   A writes since the pre-churn tick by probing all IDs.
3. Read 37 through a black-box sink N times. The baseline reads its resource
   field and experiments use a stateless service. This is a narrow control
   that can fold to a constant. It says little about mutable services.
4. Despawn by retained ID in creation order and reject every stale ID.
   The row world returns a whole row, experimental worlds clear every
   registered store. The stale result tests row lookup versus liveness.
5. The external oracle computes count × 2^40 + sum for the scans and churn.
   The maximum sum fits below 2^40. Other outputs are operation counts,
   the resource total or the expected final transform position. Each sample
   must match the entire expected dictionary before it contributes to the CSV.
   This verifies observable results. The separate operation model checks states.

The drivers differ internally. Row scans use count callbacks, prototypes
scan the A store and validate IDs at lookup. Per-component change tracking is
unsupported in production and omitted there. Whole-process comparisons include
this extra phase for prototypes. Do not rank equivalent storage costs by process
time alone. No dynamic loading, arbitrary archetype migration, parallelism or
mutable multi-store borrow was measured.

## One million entities

Each time below is a median in milliseconds. Peak is the median process
high-water mark in KiB. `packed` uses a sparse index plus dense cells.
`aligned` uses optional slots. `keyed` uses a Map. `generated` uses a sparse
index plus generated SoA fields. Mixed placements list A/B first, then rare types.

| Placement | Dense single | Dense pair | Dense peak | Sparse single | Sparse pair | Sparse peak |
|---|---:|---:|---:|---:|---:|---:|
| Production rows | 2.757 | 2.572 | 236744 | 1.892 | 1.898 | 236724 |
| packed | 1.637 | 4.183 | 219296 | 0.094 | 0.134 | 171148 |
| aligned | 1.301 | 3.320 | 659736 | 0.873 | 0.393 | 670344 |
| keyed | 1.626 | 7.559 | 194364 | 0.040 | 0.153 | 77132 |
| generated | 1.165 | 4.686 | 211916 | 0.091 | 0.127 | 173000 |
| mixed · aligned / packed | 1.563 | 3.285 | 216972 | 1.056 | 0.554 | 210720 |
| tiered · packed / keyed | 1.599 | 4.128 | 148232 | 0.054 | 0.102 | 87264 |
| split · aligned / keyed | 1.266 | 3.188 | 141716 | 0.622 | 0.693 | 196872 |
| columns · generated / keyed | 1.168 | 4.695 | 125060 | 0.046 | 0.106 | 87180 |

The sparse paired ranges for rows, tiered and columns were 1.732–1.942,
0.087–0.117 and 0.088–0.162 ms. The latter two overlap. The choice of packed
storage for an initial query driver reflects simpler relocation and less
dependence on compiler-generated code. Dense pairs favor rows at
2.369–3.096 ms versus split at 3.141–3.369 and tiered at 4.102–4.190.
The workload uses a fixed join direction. A different density or order can
change the result.

| Population and layout | Spawn | A/B fill | Cold fill | Filter | Churn | Changed | Despawn | Stale |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| Dense rows | 33.661 | 4.659 | 0.323 | 2.226 | 1.536 | — | 7.022 | 0.695 |
| Dense tiered | 17.509 | 71.862 | 1.786 | 4.227 | 11.143 | 2.208 | 23.047 | 0.833 |
| Dense split | 17.211 | 69.453 | 1.832 | 3.317 | 10.590 | 1.749 | 19.958 | 0.790 |
| Sparse rows | 34.731 | 1.395 | 0.302 | 1.365 | 0.573 | — | 7.010 | 0.745 |
| Sparse tiered | 17.464 | 14.246 | 1.796 | 0.083 | 0.957 | 2.259 | 20.297 | 0.691 |
| Sparse keyed | 17.511 | 11.449 | 1.663 | 0.145 | 1.021 | 3.411 | 28.214 | 0.612 |

For sparse tiered, cold writes incurred 300 allocations and 3,531,440
cumulative bytes. The sparse pair scan recorded zero allocations and
1,021 hardware cache misses versus 408,467 for row scans. Differences in
access count, previous phases and scheduling affect these counters. They
do not establish cache level or causality. Full sparse tiered process time
was 65.360 ms [58.855,65.985] versus rows 61.868 [58.855,63.537].
A fast sparse join does not ensure a faster lifecycle.

Rows rebuilt in 107.038 ms and occupy 171184 bytes. The unified runlab
binary rebuilt in 133.857 ms and occupies 302256 bytes. Warm unchanged
medians were 11.741 and 10.275 ms. The lab binary includes all placements,
validation code and runtime branching. It cannot attribute code size or
compile cost to an individual backend.

## Production transform baseline

The isolated tree harness times only propagation. Every node translates one
unit on X. The last node must end at 2 for a star or N for a chain. Construction
and the separate rotated deletion regression are outside the timed span.

| Nodes | Star median ns | Chain median ns |
|---:|---:|---:|
| 64 | 2665 | 61036 |
| 256 | 10410 | 990063 |
| 1024 | 41128 | 15731513 |
| 2048 | 83709 | 62819449 |

The chain cap was 2,048. Doubling from 1,024 took about four times as long
for the chain and twice as long for the star. The production algorithm is
unchanged. Repeat both shapes after the separately queued traversal rewrite.

## Repeat measurement

A second run of both release procedures in a fresh source copy on the same
host reproduced all 864 operation results across 72 ECS and eight tree cases.
The original CSVs remain intact. Selected medians below use the same five
samples per case. Brackets show the observed range for paired queries.

| 1M workload | Paired ms [min, max] | Whole process ms | Peak KiB |
|---|---:|---:|---:|
| Sparse rows | 1.913 [1.621, 2.132] | 61.237 | 236684 |
| Sparse tiered | 0.105 [0.084, 0.117] | 64.075 | 87296 |
| Dense rows | 3.152 [2.454, 3.662] | 70.592 | 236808 |
| Dense tiered | 4.173 [4.168, 4.477] | 158.067 | 148300 |

Tiered uses packed A and B with ten keyed cold stores. Its sparse join
advantage did not translate into a faster process. The sparse process
ranges overlap, and only the experimental workload includes a change scan.
At 2,048 nodes propagation took 0.082 ms for the star and 62.828 ms for
the chain. The transform rewrite remains deferred.
