# Rosetta Code: Time a function - https://rosettacode.org/wiki/Time_a_function
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Changed (D102): the time is printed in the same form as in the other languages.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Note: timing uses std.time.perf_counter_ns with the same repeat-3, grow-N-by-10 loop as the Python timeit code
# (only std.benchmark.keep is used, to stop the empty call being optimised away: the closure-based
# benchmark harness is not used, so this loop matches the other languages). Mojo cannot pass a function plus argument
# tuple, so each function is wrapped as def(Int) -> Int.
from std.time import perf_counter_ns
from std.sys import stderr
from std.benchmark import keep


def qsort(xs: List[Int]) -> List[Int]:
    if len(xs) <= 1:
        return xs.copy()
    var pivot = xs[0]
    var result = qsort([y for y in xs[1:] if y < pivot])
    result.append(pivot)
    result.extend(qsort([y for y in xs[1:] if y >= pivot]))
    return result^


def nothing(x: Int) -> Int:
    return 0


def identity(x: Int) -> Int:
    return x


def pow_2_30(x: Int) -> Int:
    return 2**30


def qsort_range(n: Int) -> Int:
    return len(qsort([i for i in range(n)]))


# Microseconds per call, best of 3 repeats, growing the call count until a run takes at least 0.2 s.
def usec(function: def(Int) thin -> Int, argument: Int) -> Float64:
    var t = 0.0
    var n = 1
    var sink = 0
    while t < 0.2:
        var best = 1.0e30
        for _ in range(3):
            var start = perf_counter_ns()
            for _ in range(n):
                sink += function(argument)
                keep(sink)
            var elapsed = Float64(perf_counter_ns() - start) / 1.0e9
            if elapsed < best:
                best = elapsed
        t = best
        n *= 10
    return round(10000000.0 * t / Float64(n), 4)


# The result goes to stdout (the same on every run); the measured time goes to stderr.
def report(label: String, function: def(Int) thin -> Int, argument: Int, result: String):
    print(label, "->", result)
    print(label, "takes", usec(function, argument), "microseconds per call", file=stderr)


def main():
    report("nothing()", nothing, 0, "none")
    report("identity(1)", identity, 1, String(identity(1)))
    report("pow(2, 30)", pow_2_30, 0, String(pow_2_30(0)))
    for n in range(10):
        var xs = List[Int]()
        for i in range(n):
            xs.append(i)
        report("qsort(range(" + String(n) + "))", qsort_range, n, String(qsort(xs)))
