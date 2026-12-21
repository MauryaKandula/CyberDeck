"""Compare two optimized rf-app libtest executables on the same generated listings."""
import argparse
import hashlib
import os
from pathlib import Path
import re
import statistics
import subprocess
import tempfile

PROBE = 'folder_view::view_cost_tests::view_cost_sorts_and_groupings'
GROUPS = {'Modified', 'Created', 'Day', 'Month', 'Year', 'Type', 'Size', 'Name'}
ROW = re.compile(r'group (\w+): ([0-9.]+)(ms|µs|ns|s)\s+rows (\d+) fingerprint (\d+)')
MS = {'ms': 1, 'µs': .001, 'ns': .000001, 's': 1000}


def sample(binary, scratch):
    with tempfile.TemporaryDirectory(dir=scratch) as profile:
        env = os.environ.copy()
        for key in ['LOCALAPPDATA', 'APPDATA', 'RUSTYFILES_CONFIG_DIR', 'TEMP', 'TMP', 'USERPROFILE', 'HOME']:
            env[key] = profile
        env.update(RUSTYFILES_MULTI_INSTANCE='1', CYBERDECK_REVIEW='1')
        result = subprocess.run([binary, '--exact', '--ignored', '--nocapture', PROBE], check=True,
                                cwd=profile, env=env, capture_output=True, encoding='utf-8', timeout=180)
    matches = ROW.findall(result.stdout)
    if '1 passed' not in result.stdout or len(matches) != len(GROUPS) or {row[0] for row in matches} != GROUPS:
        raise ValueError(result.stdout + result.stderr)
    return {key: (float(value) * MS[unit], count, fingerprint)
            for key, value, unit, count, fingerprint in matches}


def compare(before, after, scratch):
    times = {key: [[], []] for key in GROUPS}
    expected = {}
    binaries = [before.resolve(strict=True), after.resolve(strict=True)]
    for path in binaries:
        with path.open('rb') as data:
            print('SHA256', hashlib.file_digest(data, 'sha256').hexdigest(), path.name)
    if binaries[0].samefile(binaries[1]):
        raise ValueError('Need independent baseline and candidate')
    for pair in range(6):
        for index in ([0, 1] if pair % 2 == 0 else [1, 0]):
            for key, (ms, count, signature) in sample(binaries[index], scratch).items():
                if expected.setdefault(key, (count, signature)) != (count, signature):
                    raise ValueError(f'View mismatch for {key} in round {pair}')
                times[key][index].append(ms)
    print('PASS all eight row counts and view fingerprints matched for six pairs')
    for key, (a, b) in sorted(times.items()):
        print(key, *expected[key], 'before_ms', *a, 'after_ms', *b)
        print(f'{key} medians {statistics.median(a):.3f} ms -> {statistics.median(b):.3f} ms')


if __name__ == '__main__':
    parser = argparse.ArgumentParser()
    for arg in ['before', 'after', 'scratch']:
        parser.add_argument(arg, type=Path)
    compare(**vars(parser.parse_args()))
