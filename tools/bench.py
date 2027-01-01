"""Linux process timing, peak RSS and aggregate statistics for Blood executables."""
import os
import pathlib
import statistics
import subprocess
import sys
import time

profile = sys.argv[1] if len(sys.argv) > 1 else 'release'
assert profile in ('release', 'dev')
pathlib.Path('out').mkdir(exist_ok=True)
build = ['blood', 'build', 'headless.main', '--' + profile, '-o', 'out/headless']
subprocess.run(build, check=True)
subprocess.run(['blood', 'build', 'measure.main', '--' + profile, '-o', 'out/measure'], check=True)
print('Profile', profile, 'median [min,max], ns except RSS in KiB')
print('N spawn insert single pair mutate remove queue flush schedule star vec_push')
data = {}
for args in [['out/measure'], ['out/headless'], build, ['blood', 'test']]:
    for rep in range(6):
        start = time.monotonic_ns()
        p = subprocess.run(['/usr/bin/time', '-f', '%M', '-o', 'out/rss', *args],
                           check=True, stdout=subprocess.PIPE, text=True,
                           env=dict(os.environ, BLOOD_NO_VERDICT_CACHE='1'))
        duration = time.monotonic_ns() - start
        if not rep:
            continue
        if args[0] == 'out/measure':
            for line in p.stdout.splitlines():
                size, *times = map(int, line.split())
                data.setdefault(size, []).append(times)
        data.setdefault(' '.join(args), []).append([duration, int(pathlib.Path('out/rss').read_text())])
for key, rows in data.items():
    print(key, *(f'{statistics.median(c)} [{min(c)},{max(c)}]' for c in zip(*rows)))
