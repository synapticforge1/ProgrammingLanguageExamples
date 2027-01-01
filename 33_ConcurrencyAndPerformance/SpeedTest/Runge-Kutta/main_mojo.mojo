# Rosetta Code: Runge-Kutta method - https://rosettacode.org/wiki/Runge-Kutta_method
# Transliterated from main_py.py. Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo --fp-mode contract=off ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Solves y' = t * sqrt(y) from t = 0 to 10 with fourth-order Runge-Kutta (RK4). From y(0) = 1 the exact y(10) is 676.
# A step needs the result of the step before it, so one long run cannot be split up. Two restructured forms do better:
# extrapolation takes a few large steps and cancels their errors, and many start values can go side by side, one step at a time.
# The results go to stdout, the times to stderr.
# Note: Mojo computes a * b + c with one rounding instead of two where the processor can. `--fp-mode contract=off` above turns
# that off, so the results are the same everywhere.
from std.math import sqrt
from std.sys import simd_width_of, stderr
from std.time import perf_counter_ns

comptime END = 10.0


def slope(t: Float64, y: Float64) -> Float64:
    return t * sqrt(y)


# The textbook form: works for any slope function and keeps every point.
def general(f: def(Float64, Float64) thin -> Float64, steps: Int) -> Float64:
    var h = END / Float64(steps)
    var ys = List[Float64](length=steps + 1, fill=1.0)
    for i in range(steps):
        var t = Float64(i) * h
        var y = ys[i]
        var k1 = h * f(t, y)
        var k2 = h * f(t + h / 2, y + k1 / 2)
        var k3 = h * f(t + h / 2, y + k2 / 2)
        var k4 = h * f(t + h, y + k3)
        ys[i + 1] = y + (k1 + 2 * k2 + 2 * k3 + k4) / 6
    return ys[steps]


# The same method with the slope written into the loop, and only the last point kept.
def written_out(start: Float64, steps: Int) -> Float64:
    var h = END / Float64(steps)
    var half = h / 2
    var sixth = h / 6
    var y = start
    for i in range(steps):
        var t = Float64(i) * h
        var mid = t + half
        var a = t * sqrt(y)
        var b = mid * sqrt(y + half * a)
        var c = mid * sqrt(y + half * b)
        var d = (t + h) * sqrt(y + h * c)
        y += sixth * (a + 2 * (b + c) + d)
    return y


# Crosses each large step 7 times with the midpoint rule, in 2, 4, ... 14 parts, and extrapolates to infinitely many parts.
def extrapolation(f: def(Float64, Float64) thin -> Float64, steps: Int) -> Float64:
    var h = END / Float64(steps)
    var y = 1.0
    var table = Array[Float64, 7](fill=0.0)
    for i in range(steps):
        var t = Float64(i) * h
        var first = f(t, y)
        for k in range(7):
            var parts = 2 * (k + 1)
            var part = h / Float64(parts)
            var before = y
            var now = y + part * first
            for s in range(1, parts):
                var next = before + 2 * part * f(t + Float64(s) * part, now)
                before = now
                now = next
            table[k] = (before + now + part * f(t + h, now)) / 2
            for j in range(k - 1, -1, -1):
                var ratio = Float64(parts) / Float64(2 * (j + 1))
                table[j] = table[j + 1] + (table[j + 1] - table[j]) / (ratio * ratio - 1)
        y = table[0]
    return y


# Finishes one start value before it begins the next.
def one_by_one(mut ys: List[Float64], steps: Int):
    for i in range(len(ys)):
        ys[i] = written_out(ys[i], steps)


# Takes `width` values that stand side by side one step further.
@always_inline
def one_step[width: Int](mut ys: List[Float64], i: Int, t: Float64, h: Float64):
    var half = h / 2
    var mid = t + half
    var y = ys.unsafe_ptr().unsafe_load[width=width](i)
    var a = t * sqrt(y)
    var b = mid * sqrt(y + half * a)
    var c = mid * sqrt(y + half * b)
    var d = (t + h) * sqrt(y + h * c)
    ys.unsafe_ptr().unsafe_store(i, y + (h / 6) * (a + 2 * (b + c) + d))


# Takes every start value one step further, then does the next step. The values do not depend on each other, so a SIMD value
# holds several of them: four registers' worth, which keeps the processor's square root units busy.
def side_by_side(mut ys: List[Float64], steps: Int):
    comptime width = 4 * simd_width_of[DType.float64]()
    var h = END / Float64(steps)
    var in_vectors = len(ys) // width * width
    for step in range(steps):
        var t = Float64(step) * h
        for i in range(0, in_vectors, width):
            one_step[width](ys, i, t, h)
        for i in range(in_vectors, len(ys)):
            one_step[1](ys, i, t, h)


# format() takes no precision, so the decimals are written by hand.
def decimals(x: Float64, digits: Int) -> String:
    var scale = 10**digits
    var scaled = Int(x * Float64(scale) + 0.5)
    return String(scaled // scale) + "." + String(scaled % scale + scale)[byte=1:]


def report_one(name: String, steps: Int, solve: def(Int) thin -> Float64):
    var start = perf_counter_ns()
    var y = solve(steps)
    var ms = Float64(perf_counter_ns() - start) / 1e6
    var title = String("One start value, ", name, ", ", steps, " steps: ")
    # Neighbouring floats near 676 are 2^-43 apart, so this is a whole number.
    var units = Int((y - 676) * Float64(1 << 43))
    print(title, "y(10) = ", decimals(y, 6), ", off by ", units, " units in the last place", sep="")
    print(title, decimals(ms, 3), " ms", sep="", file=stderr)


def report_many(name: String, steps: Int, solve: def(mut List[Float64], Int) thin -> None):
    var ys = [1 + Float64(i) / 100 for i in range(1000)]
    var start = perf_counter_ns()
    solve(ys, steps)
    var ms = Float64(perf_counter_ns() - start) / 1e6
    var total = 0.0
    for y in ys:
        total += y
    var title = String(len(ys), " start values, ", name, ", ", steps, " steps: ")
    print(title, "sum of y(10) = ", decimals(total, 6), sep="")
    print(title, decimals(ms, 3), " ms", sep="", file=stderr)


def run_general(steps: Int) -> Float64:
    return general(slope, steps)


def run_written_out(steps: Int) -> Float64:
    return written_out(1.0, steps)


def run_extrapolation(steps: Int) -> Float64:
    return extrapolation(slope, steps)


def main():
    report_one("general", 1000000, run_general)
    report_one("written out", 1000000, run_written_out)
    report_one("extrapolation", 10, run_extrapolation)
    report_many("one by one", 1000, one_by_one)
    report_many("side by side", 1000, side_by_side)
