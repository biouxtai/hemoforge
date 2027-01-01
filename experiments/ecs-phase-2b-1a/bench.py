"""Build the disposable client, validate every emitted stage and write CSV to stdout."""
import csv
from pathlib import Path
import subprocess
import sys
import tempfile

ROOT = Path(__file__).resolve().parent
writer = csv.writer(sys.stdout, lineterminator="\n")
writer.writerow("mode n refs run stage ns allocations heap_bytes result process_kib".split())


def sample(work, mode, n, copies, repetition):
    args = ["/usr/bin/time", "-f", "%M", "-o", "rss", "./run", mode, str(n), str(copies)]
    lines = subprocess.check_output(args, cwd=work, text=True).splitlines()
    rss = int((work / "rss").read_text())
    if lines.pop(0) != "sizes 32 32":
        raise ValueError("Review reference and optional handle sizes on this target")
    total = n * (n + 1) // 2
    expected = dict(insert=n, recover=n * copies, validate=total * copies,
                    cancel=total + n * copies, release=0, scan=total, churn=total + n,
                    shutdown=n) if n else dict(create=10000)
    for line in lines:
        stage, ns, allocations, heap, result = line.split()
        if expected.pop(stage) != int(result):
            raise ValueError(line)
        writer.writerow([mode, n, copies, repetition, stage, ns, allocations, heap, result, rss])
    if expected:
        raise ValueError(expected)


with tempfile.TemporaryDirectory() as tmp:
    work = Path(tmp)
    subprocess.run(["bash", ROOT / "setup.sh", work], check=True)
    subprocess.run(["blood", "--frozen", "build", "recovery.main", "--release", "-o", "run"],
                   cwd=work, check=True, stdout=sys.stderr)
    for rep in range(5):
        for n, copies in [(0, 0), (100000, 1), (100000, 3), (1000000, 1), (1000000, 3)]:
            for mode in (["directory", "direct"] if rep % 2 == 0 else ["direct", "directory"]):
                sample(work, mode, n, copies, rep)
