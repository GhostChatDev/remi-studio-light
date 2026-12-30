"""Makes every figure, thing and sound of this game anew, on all cores, in seconds: python3 tools/sculpt/make.py. Needs numpy."""
import subprocess, sys, os, concurrent.futures
HERE = os.path.dirname(os.path.abspath(__file__))
JOBS = [('people.py', w) for w in ('ranger', 'skink', 'nipper', 'boiler')] + [('things.py', w) for w in 'house ship tank pump core rock1 rock2 rock3 stone crate barrel sacks cactus lamp skull fire med'.split()] + [('sounds.py',)]
def one(job): return job, subprocess.run([sys.executable, os.path.join(HERE, job[0]), *job[1:]], capture_output=True, text=True)
if __name__ == '__main__':
    try: import numpy
    except ImportError: sys.exit('numpy is missing: python3 -m pip install numpy')
    os.makedirs(os.path.join(HERE, '../../sound'), exist_ok=True)
    with concurrent.futures.ThreadPoolExecutor(os.cpu_count()) as pool: bad = [(j, r.stderr) for j, r in pool.map(one, JOBS) if r.returncode]
    for j, why in bad: print('NOT MADE', *j, why)
    print('made', len(JOBS) - len(bad), 'of', len(JOBS)); sys.exit(1 if bad else 0)
