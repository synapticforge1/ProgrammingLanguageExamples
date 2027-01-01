# Rosetta Code: Gaussian elimination - https://rosettacode.org/wiki/Gaussian_elimination
# Transliterated from main_py.py. Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Solves 500 equations with 500 unknowns. Each equation is a row of numbers, and the last number is its right-hand side.
# The textbook form clears one column at a time, so it goes through the whole remaining matrix 500 times. The fastest form is the
# best one found for this language: a library, or clearing eight columns at a time, which goes through the matrix only 63 times.
# The results go to stdout, the times to stderr.
from std.math import fma
from std.sys import simd_width_of, stderr
from std.time import perf_counter_ns


# n rows of n + 1 whole numbers from -1000 to 1000, one row after another. The answers are 1, 2, ... 10, 1, 2, ...
def equations(n: Int) -> List[Float64]:
    var numbers = List[Float64](capacity=n * (n + 1))
    var seed = 1
    for _ in range(n):
        var total = 0
        for j in range(n):
            seed = seed * 48271 % 2147483647
            var number = seed % 2001 - 1000
            numbers.append(Float64(number))
            total += number * (j % 10 + 1)
        numbers.append(Float64(total))
    return numbers^


# Moves the row with the largest number in column k up to row k, from column `start` on. This keeps rounding errors small.
def pivot(mut a: List[Float64], n: Int, k: Int, start: Int):
    var w = n + 1
    var best = k
    for i in range(k + 1, n):
        if abs(a[i * w + k]) > abs(a[best * w + k]):
            best = i
    if best != k:
        for j in range(start, w):
            var t = a[k * w + j]
            a[k * w + j] = a[best * w + j]
            a[best * w + j] = t


# Finds the answers from the last one to the first.
def answers(a: List[Float64], n: Int) -> List[Float64]:
    var x = List[Float64](length=n, fill=0.0)
    for i in range(n - 1, -1, -1):
        var row = i * (n + 1)
        var rest = a[row + n]
        for j in range(i + 1, n):
            rest -= a[row + j] * x[j]
        x[i] = rest / a[row + i]
    return x^


# Clears one column at a time.
def row_by_row(mut a: List[Float64], n: Int):
    var w = n + 1
    for k in range(n):
        pivot(a, n, k, k)
        for i in range(k + 1, n):
            var factor = a[i * w + k] / a[k * w + k]
            for j in range(k + 1, w):
                a[i * w + j] -= factor * a[k * w + j]


# Takes `count` rows from the row that starts at `row`, each times its factor, for the columns start..end-1. The rows start at
# `top`, w numbers apart, and the factors at `factors`. A SIMD value holds several numbers of a row.
def subtract[count: Int](mut a: List[Float64], row: Int, top: Int, factors: Int, w: Int, start: Int, end: Int):
    comptime width = 4 * simd_width_of[DType.float64]()
    var p = a.unsafe_ptr()
    var f = Array[Float64, count](fill=0.0)
    for m in range(count):
        f[m] = -p[unsafe_offset=factors + m]
    var j = start
    while j + width <= end:
        var numbers = p.unsafe_load[width=width](row + j)
        comptime for m in range(count):
            numbers = fma(SIMD[DType.float64, width](f[m]), p.unsafe_load[width=width](top + m * w + j), numbers)
        p.unsafe_store(row + j, numbers)
        j += width
    while j < end:
        for m in range(count):
            a[row + j] += f[m] * a[top + m * w + j]
        j += 1


# Clears eight columns at a time.
def eight_columns(mut a: List[Float64], n: Int):
    var w = n + 1
    for first in range(0, n, 8):
        var last = min(first + 8, n)
        # Clear the eight columns by themselves, and keep each factor in the place that it cleared.
        for k in range(first, last):
            pivot(a, n, k, first)
            for i in range(k + 1, n):
                var factor = a[i * w + k] / a[k * w + k]
                a[i * w + k] = factor
                for j in range(k + 1, last):
                    a[i * w + j] -= factor * a[k * w + j]
        # Bring the rest of the eight rows up to date, then subtract all eight from each row below.
        for i in range(first + 1, last):
            for k in range(first, i):
                subtract[1](a, i * w, k * w, i * w + k, w, last, w)
        for i in range(last, n):
            subtract[8](a, i * w, first * w, i * w + first, w, last, w)


# format() takes no precision, so the decimals are written by hand.
def decimals(x: Float64, digits: Int) -> String:
    var scale = 10**digits
    var scaled = Int(x * Float64(scale) + 0.5)
    return String(scaled // scale) + "." + String(scaled % scale + scale)[byte=1:]


def report(name: String, n: Int, eliminate: def(mut List[Float64], Int) thin -> None):
    var a = equations(n)
    var start = perf_counter_ns()
    eliminate(a, n)
    var x = answers(a, n)
    var ms = Float64(perf_counter_ns() - start) / 1e6
    var total = 0.0
    var worst = 0.0
    for i in range(n):
        total += x[i]
        worst = max(worst, abs(x[i] - Float64(i % 10 + 1)))
    var verdict = "below" if worst < 1e-9 else "NOT below"
    var title = String(name, ", ", n, " equations: ")
    print(title, "sum of the answers = ", decimals(total, 6), ", largest error ", verdict, " 0.000000001", sep="")
    print(title, decimals(ms, 3), " ms", sep="", file=stderr)


def main():
    report("Row by row", 500, row_by_row)
    report("Fastest form", 500, eight_columns)
