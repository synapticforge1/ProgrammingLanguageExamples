# Original benchmark from this collection (not a Rosetta Code task): Calc_N
# Existing Python version from this collection (written before the 18-language conversion).
# /// script
# dependencies = [
#     "numba>=0.63.1",
# ]
# ///

import sys
import time
from numba import njit, prange # type: ignore

@njit(parallel=True, cache=True)
def worker_numba(n):
    max_a1 = n // 8
    if max_a1 == 0:
        return 0

    total_ans = 0
    # prange automatically parallelizes this loop across all cores
    for a1 in prange(1, max_a1 + 1):
        partial_ans = 0
        r1 = n - a1
        max_a2 = r1 // 7
        for a2 in range(a1, max_a2 + 1):
            r2 = r1 - a2
            max_a3 = r2 // 6
            for a3 in range(a2, max_a3 + 1):
                r3 = r2 - a3
                max_a4 = r3 // 5
                for a4 in range(a3, max_a4 + 1):
                    r4 = r3 - a4
                    max_a5 = r4 // 4
                    for a5 in range(a4, max_a5 + 1):
                        r5 = r4 - a5
                        max_a6 = r5 // 3
                        for a6 in range(a5, max_a6 + 1):
                            r6 = r5 - a6
                            max_a7 = r6 // 2
                            for a7 in range(a6, max_a7 + 1):
                                a8 = r6 - a7
                                partial_ans += a1 ^ a2 ^ a3 ^ a4 ^ a5 ^ a6 ^ a7 ^ a8
        
        # Numba handles the atomic addition for total_ans automatically
        total_ans += partial_ans
        
    return total_ans

def calc_n(n):
    t1 = time.perf_counter()
    ans = worker_numba(n)
    cost = time.perf_counter() - t1
    print(f"n = {n}, ans = {ans}")
    print(f"n = {n}, cost = {cost:.6f}s", file=sys.stderr)

if __name__ == "__main__":
    # The first call will include a small "compilation" delay
    test_values = [100, 160, 300, 400, 500, 600]
    for val in test_values:
        calc_n(val)