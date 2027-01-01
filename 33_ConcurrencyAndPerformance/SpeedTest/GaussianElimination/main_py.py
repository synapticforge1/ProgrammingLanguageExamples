# /// script
# dependencies = [
#     "numpy>=2.4.0",
# ]
# ///
# Rosetta Code: Gaussian elimination - https://rosettacode.org/wiki/Gaussian_elimination
# Based on this collection's earlier Python versions (SpeedTest_GaussianElimination, now only in the git history). See ATTRIBUTION.md.
# Solves 500 equations with 500 unknowns. Each equation is a row of numbers, and the last number is its right-hand side.
# The textbook form clears one column at a time, so it goes through the whole remaining matrix 500 times. The fastest form is the
# best one found for this language: a library, or clearing eight columns at a time, which goes through the matrix only 63 times.
# The results go to stdout, the times to stderr.
import sys
import time

import numpy as np


# The equations as rows of whole numbers from -1000 to 1000. The answers are 1, 2, ... 10, 1, 2, ...
def equations(n):
    seed = 1
    rows = []
    for _ in range(n):
        row = []
        total = 0
        for j in range(n):
            seed = seed * 48271 % 2147483647
            number = seed % 2001 - 1000
            row.append(float(number))
            total += number * (j % 10 + 1)
        row.append(float(total))
        rows.append(row)
    return rows


# Clears one column at a time, then finds the answers from the last one to the first.
def row_by_row(rows):
    n = len(rows)
    for k in range(n):
        # The largest number in the column becomes the pivot, which keeps rounding errors small.
        pivot = max(range(k, n), key=lambda i: abs(rows[i][k]))
        rows[k], rows[pivot] = rows[pivot], rows[k]
        top = rows[k]
        for i in range(k + 1, n):
            row = rows[i]
            factor = row[k] / top[k]
            for j in range(k + 1, n + 1):
                row[j] -= factor * top[j]
    answers = [0.0] * n
    for i in range(n - 1, -1, -1):
        rest = rows[i][n]
        for j in range(i + 1, n):
            rest -= rows[i][j] * answers[j]
        answers[i] = rest / rows[i][i]
    return answers


# NumPy hands the matrix to LAPACK, a library of compiled code for linear algebra.
def with_numpy(rows):
    return np.linalg.solve(rows[:, :-1], rows[:, -1])


def report(name, rows, solve):
    n = len(rows)
    start = time.perf_counter()
    answers = solve(rows)
    ms = (time.perf_counter() - start) * 1000
    total = worst = 0.0
    for i in range(n):
        total += answers[i]
        worst = max(worst, abs(answers[i] - (i % 10 + 1)))
    verdict = "below" if worst < 1e-9 else "NOT below"
    print(f"{name}, {n} equations: sum of the answers = {total:.6f}, largest error {verdict} 0.000000001")
    print(f"{name}, {n} equations: {ms:.3f} ms", file=sys.stderr)


if __name__ == "__main__":
    report("Row by row", equations(500), row_by_row)
    report("Fastest form", np.array(equations(500)), with_numpy)
