# Rosetta Code: Time a function - https://rosettacode.org/wiki/Time_a_function
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Changed (D102): the time is printed in the same form as in the other languages.
import sys, timeit

def qsort(L):
    return (qsort([y for y in L[1:] if y <  L[0]]) + 
            [L[0]] + 
            qsort([y for y in L[1:] if y >= L[0]])) if len(L) > 1 else L

def usec(function, arguments):
    modname, funcname = __name__, function.__name__
    timer = timeit.Timer(stmt='%(funcname)s(*args)' % vars(),
                         setup='from %(modname)s import %(funcname)s; args=%(arguments)r' % vars())
    try:
        t, N = 0, 1
        while t < 0.2:            
            t = min(timer.repeat(repeat=3, number=N))            
            N *= 10
        microseconds = 10000000 * t / N # per loop
        return microseconds 
    except:
        timer.print_exc(file=sys.stderr)
        raise

from math import pow
def nothing(): pass
def identity(x): return x

# The result goes to stdout (the same on every run); the measured time goes to stderr.
def report(label, function, arguments, result):
    print(label, '->', result)
    print(f'{label} takes {usec(function, arguments):.4f} microseconds per call', file=sys.stderr)

report('nothing()', nothing, [], 'none')
report('identity(1)', identity, [1], identity(1))
report('pow(2, 30)', pow, (2, 30), int(pow(2, 30)))
for n in range(10):
    report('qsort(range(%d))' % n, qsort, (range(n),), list(qsort(range(n))))
