# /// script
# dependencies = [
#     "numpy>=2.4.0",
# ]
# ///
# Rosetta Code: Runge-Kutta method - https://rosettacode.org/wiki/Runge-Kutta_method
# Based on this collection's earlier versions (01_Mathematics/NumericalMethods/Runge-KuttaMethod, and SpeedTest_RungeKutta in the git history). See ATTRIBUTION.md.
# Solves y' = t * sqrt(y) from t = 0 to 10 with fourth-order Runge-Kutta (RK4). From y(0) = 1 the exact y(10) is 676.
# A step needs the result of the step before it, so one long run cannot be split up. Two restructured forms do better:
# extrapolation takes a few large steps and cancels their errors, and many start values can go side by side, one step at a time.
# The results go to stdout, the times to stderr.
import sys
import time
from math import sqrt

import numpy as np

END = 10.0


def slope(t, y):
    return t * sqrt(y)


# The textbook form: works for any slope function and keeps every point.
def general(f, steps):
    h = END / steps
    ys = [1.0] * (steps + 1)
    for i in range(steps):
        t, y = i * h, ys[i]
        k1 = h * f(t, y)
        k2 = h * f(t + h / 2, y + k1 / 2)
        k3 = h * f(t + h / 2, y + k2 / 2)
        k4 = h * f(t + h, y + k3)
        ys[i + 1] = y + (k1 + 2 * k2 + 2 * k3 + k4) / 6
    return ys[steps]


# The same method with the slope written into the loop, and only the last point kept.
def written_out(y, steps):
    h = END / steps
    half, sixth = h / 2, h / 6
    for i in range(steps):
        t = i * h
        mid = t + half
        a = t * sqrt(y)
        b = mid * sqrt(y + half * a)
        c = mid * sqrt(y + half * b)
        d = (t + h) * sqrt(y + h * c)
        y += sixth * (a + 2 * (b + c) + d)
    return y


# Crosses each large step 7 times with the midpoint rule, in 2, 4, ... 14 parts, and extrapolates to infinitely many parts.
def extrapolation(f, steps):
    h = END / steps
    y = 1.0
    table = [0.0] * 7
    for i in range(steps):
        t = i * h
        first = f(t, y)
        for k in range(7):
            parts = 2 * (k + 1)
            part = h / parts
            before, now = y, y + part * first
            for s in range(1, parts):
                before, now = now, before + 2 * part * f(t + s * part, now)
            table[k] = (before + now + part * f(t + h, now)) / 2
            for j in range(k - 1, -1, -1):
                ratio = parts / (2 * (j + 1))
                table[j] = table[j + 1] + (table[j + 1] - table[j]) / (ratio * ratio - 1)
        y = table[0]
    return y


# Finishes one start value before it begins the next.
def one_by_one(ys, steps):
    return [written_out(y, steps) for y in ys]


# Takes every start value one step further, then does the next step. NumPy works on all values in one call, in compiled code. The
# same loop in plain Python took 15 times as long.
def side_by_side(ys, steps):
    h = END / steps
    half, sixth = h / 2, h / 6
    ys = np.array(ys)
    for i in range(steps):
        t = i * h
        mid = t + half
        a = t * np.sqrt(ys)
        b = mid * np.sqrt(ys + half * a)
        c = mid * np.sqrt(ys + half * b)
        d = (t + h) * np.sqrt(ys + h * c)
        ys += sixth * (a + 2 * (b + c) + d)
    return ys.tolist()


def report_one(name, steps, solve):
    start = time.perf_counter()
    y = solve(steps)
    ms = (time.perf_counter() - start) * 1000
    # Neighbouring floats near 676 are 2^-43 apart, so this is a whole number.
    units = int((y - 676) * 2.0 ** 43)
    print(f"One start value, {name}, {steps} steps: y(10) = {y:.6f}, off by {units} units in the last place")
    print(f"One start value, {name}, {steps} steps: {ms:.3f} ms", file=sys.stderr)


def report_many(name, steps, solve):
    ys = [1 + i / 100 for i in range(1000)]
    start = time.perf_counter()
    ends = solve(ys, steps)
    ms = (time.perf_counter() - start) * 1000
    total = 0.0
    for y in ends:
        total += y
    print(f"{len(ys)} start values, {name}, {steps} steps: sum of y(10) = {total:.6f}")
    print(f"{len(ys)} start values, {name}, {steps} steps: {ms:.3f} ms", file=sys.stderr)


if __name__ == "__main__":
    report_one("general", 1000000, lambda steps: general(slope, steps))
    report_one("written out", 1000000, lambda steps: written_out(1.0, steps))
    report_one("extrapolation", 10, lambda steps: extrapolation(slope, steps))
    report_many("one by one", 1000, one_by_one)
    report_many("side by side", 1000, side_by_side)
