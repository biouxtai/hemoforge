"""Linux orchestration only. All storage and measured operations are Blood."""
import collections
import csv
import functools
import os
from pathlib import Path
import resource
import statistics
import subprocess
import time

os.chdir(Path(__file__).resolve().parent)
OUT = Path("out").resolve()
RESULT = Path("results")
REPS = 5
SIZES = [1000, 10000, 100000, 1000000]
MODES = ["rows", "packed", "aligned", "mixed", "keyed", "tiered", "split", "generated", "columns"]
subprocess.run(["bash", "bench/setup.sh"], check=True)


def bounded():
    resource.setrlimit(resource.RLIMIT_AS, (2 << 30, 2 << 30))


def run(args, cwd=".", **kw):
    return subprocess.run(args, cwd=cwd, check=True, text=True, capture_output=True,
                          timeout=45, **kw).stdout


def summary(series):
    return [int(statistics.median(series)), min(series), max(series)]


@functools.cache
def oracle(n, dense):
    # Separate count and sum within a u64. The largest sum is n*(n+2).
    unit = 1 << 40
    assert n * (n + 2) < unit
    r = dict.fromkeys("populate single paired filtered churn changed cold".split(), 0)
    r.update(spawn=n, resource=n * 37, despawn=n, stale=n)
    for i in range(n):
        j = (i + 37) % 256
        left = dense or j % 64 == 0
        right = dense or j < 64
        r["cold"] += 10 * (j == 0)
        r["populate"] += left + right
        if left:
            r["single"] += unit + i + 1
            if i % 3 == 0:
                r["churn"] += unit + i + 1
                r["changed"] += 1
            if right:
                r["paired"] += unit + 2 * i + 3
                if i % 3 == 1:
                    r["filtered"] += unit + 2 * i + 3
    r["after"] = r["single"] + r["changed"]
    return r


builds = []
for binary, directory in [("rows", "out/base"), ("trees", "out/base"), ("runlab", ".")]:
    exe = OUT / binary
    args = ["blood", "--frozen", "build", binary + ".main", "--release", "-o", str(exe)]
    run(args, directory)
    for option in ("rebuild", "warm"):
        durations = []
        for _ in range(REPS):
            if option == "rebuild":
                exe.unlink(missing_ok=True)
            env = os.environ.copy()
            if option == "rebuild":
                env["BLOOD_OBJ_CACHE"] = "0"
            start = time.monotonic_ns()
            run(args, directory, env=env)
            durations.append(time.monotonic_ns() - start)
        builds.append([binary, option, exe.stat().st_size, *summary(durations)])


def sample(n, pop, mode):
    if mode == "trees":
        cmd, goal = ["trees", str(n), pop], {"propagate": n if pop == "chain" else 2}
    else:
        cmd = ["rows" if mode == "rows" else "runlab", str(n), pop, mode]
        goal = oracle(n, pop == "dense").copy()
        if mode == "rows":
            goal.pop("changed")
    cmd[0] = str(OUT / cmd[0])
    start = time.monotonic_ns()
    raw = run(["/usr/bin/time", "-f", "%M", "-o", "out/rss", *cmd], preexec_fn=bounded)
    elapsed = time.monotonic_ns() - start
    observed, data = {}, {}
    for line in raw.splitlines():
        op, ns, alloc, size, copies, misses, result = line.split()
        observed[op] = int(result)
        data[op] = (int(ns), int(alloc), int(size), int(copies),
                    None if misses == "-" else int(misses), int(result))
    if observed != goal:
        raise ValueError((cmd, observed, goal))
    return data, (elapsed, int(Path("out/rss").read_text()))


ops, totals = [], []
for sizes, populations, modes in [
    (SIZES, ["dense", "sparse"], MODES),
    ([64, 256, 1024, 2048], ["star", "chain"], ["trees"]),
]:
    for n in sizes:
        for pop in populations:
            print(n, pop, flush=True)
            for mode in modes:
                sample(n, pop, mode)  # untimed validation and warm-up
            timings = collections.defaultdict(list)
            processes = collections.defaultdict(list)
            for rep in range(REPS):
                k = rep % len(modes)
                for mode in modes[k:] + modes[:k]:
                    data, stats = sample(n, pop, mode)
                    processes[mode].append(stats)
                    for op, values in data.items():
                        timings[mode, op].append(values)
            for (mode, op), values in timings.items():
                ns, alloc, size, copies, misses, result = zip(*values)
                cache = None if None in misses else statistics.median(misses)
                ops.append([n, pop, mode, op, *summary(ns), statistics.median(alloc),
                            statistics.median(size), statistics.median(copies), cache, result[0]])
            for mode, values in processes.items():
                duration, rss = zip(*values)
                totals.append([n, pop, mode, *summary(duration), *summary(rss)])


def save(name, header, rows):
    with (RESULT / name).open("w") as output:
        writer = csv.writer(output, lineterminator="\n")
        writer.writerow(header.split())
        writer.writerows(rows)


save("build.csv", "binary cache executable_bytes median_ns min_ns max_ns", builds)
save("operations.csv", "n population mode op median_ns min_ns max_ns allocations heap_bytes copies cache_misses result", ops)
save("process.csv", "n population mode median_ns min_ns max_ns peak_kib min_kib max_kib", totals)
