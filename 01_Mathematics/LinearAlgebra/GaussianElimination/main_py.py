# Rosetta Code: Gaussian elimination - https://rosettacode.org/wiki/Gaussian_elimination
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Changed (D74): each value is rounded to 14 significant digits (fmt) and printed as a list, because the last digits depend on how the compiler orders the arithmetic. Changed (D18): the time goes to stderr, so stdout is deterministic.
import sys
import time

def fmt(x):
    return repr(float(f"{x:.14g}"))

# Lower Upper Solver
def lusolve(A, b, update):
    lu = ludcmp(A, update)
    if lu is None:
        return  # Singular Matrix!
    return lubksb(lu, b, update)

# Lower Upper Decomposition
def ludcmp(A, update):
    # A is a matrix that we want to decompose into Lower and Upper matrices.
    d = True
    n = len(A)
    idx = [None] * n  # Output vector with row permutations from partial pivoting
    vv = [None] * n   # Scaling information

    for i in range(n):
        max_val = 0
        for j in range(n):
            temp = abs(A[i][j])
            if temp > max_val:
                max_val = temp
        if max_val == 0:
            return  # Singular Matrix!
        vv[i] = 1 / max_val  # Scaling

    if not update:  # make a copy of A 
        Acpy = [None] * n
        for i in range(n):
            Ai = A[i]
            Acpyi = [None] * len(Ai)
            for j in range(len(Ai)):
                Acpyi[j] = Ai[j]
            Acpy[i] = Acpyi
        A = Acpy

    tiny = 1e-20  # in case pivot element is zero
    i = 0
    while True:
        for j in range(i):
            sum_val = A[j][i]
            for k in range(j):
                sum_val -= A[j][k] * A[k][i]
            A[j][i] = sum_val
        jmax = 0
        max_val = 0
        for j in range(i, n):
            sum_val = A[j][i]
            for k in range(i):
                sum_val -= A[j][k] * A[k][i]
            A[j][i] = sum_val
            temp = vv[j] * abs(sum_val)
            if temp >= max_val:
                max_val = temp
                jmax = j
        if i <= jmax:
            for j in range(n):
                temp = A[jmax][j]
                A[jmax][j] = A[i][j]
                A[i][j] = temp
            d = not d
            vv[jmax] = vv[i]
        idx[i] = jmax
        if i == n - 1:
            break
        temp = A[i][i]
        if temp == 0:
            A[i][i] = temp = tiny
        temp = 1 / temp
        for j in range(i + 1, n):
            A[j][i] *= temp
        i += 1
    return {"A": A, "idx": idx, "d": d}

# Lower Upper Back Substitution
def lubksb(lu, b, update):
    # solves the set of n linear equations A*x = b.
    # lu is the object containing A, idx and d as determined by the routine ludcmp.
    A = lu["A"]
    idx = lu["idx"]
    n = len(idx)

    if not update:  # make a copy of b
        bcpy = [None] * n
        for i in range(len(b)):
            bcpy[i] = b[i]
        b = bcpy

    ii = -1
    for i in range(n):
        ix = idx[i]
        sum_val = b[ix]
        b[ix] = b[i]
        if ii > -1:
            for j in range(ii, i):
                sum_val -= A[i][j] * b[j]
        elif sum_val:
            ii = i
        b[i] = sum_val
    for i in range(n - 1, -1, -1):
        sum_val = b[i]
        for j in range(i + 1, n):
            sum_val -= A[i][j] * b[j]
        b[i] = sum_val / A[i][i]
    return b  # solution vector x

if __name__ == "__main__":
    start_time = time.time_ns()
    result = lusolve(
        [
            [1.00, 0.00, 0.00,  0.00,  0.00,   0.00],
            [1.00, 0.63, 0.39,  0.25,  0.16,   0.10],
            [1.00, 1.26, 1.58,  1.98,  2.49,   3.13],
            [1.00, 1.88, 3.55,  6.70, 12.62,  23.80],
            [1.00, 2.51, 6.32, 15.88, 39.90, 100.28],
            [1.00, 3.14, 9.87, 31.01, 97.41, 306.02]
        ],
        [-0.01, 0.61, 0.91,  0.99,  0.60,   0.02],
        True
    )
    end_time = time.time_ns()
    print("[" + ", ".join(fmt(x) for x in result) + "]")
    print("Time: ", end_time - start_time, "ns", file=sys.stderr)
