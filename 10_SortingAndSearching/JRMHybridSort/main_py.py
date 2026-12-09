# /// script
# dependencies = [
#     "numpy>=2.4.1",
# ]
# ///
import time
import random
import numpy as np # type: ignore

def numpy_engine_sort(arr):
    """The heavy-lifter for large datasets."""
    data = np.asanyarray(arr)
    
    # Vectorized Uber-Scan
    diffs = np.diff(data)
    if np.all(diffs >= 0): return data
    if np.all(diffs <= 0): return data[::-1]
    
    mini, maxi = data.min(), data.max()
    if mini == maxi: return data

    # Decision logic
    data_range = maxi - mini
    if data_range < data.size * 5 and mini >= 0:
        return np.sort(data, kind='stable')
    else:
        return np.sort(data, kind='quicksort')

def python_hybrid_sort(arr):
    n = len(arr)
    
    # 1. Size Threshold
    if n < 10000:
        return sorted(arr)
    
    # 2. HEURISTIC LITE-SCAN (Pure Python)
    # Check just the first, middle, and last to guess if it's "Structured"
    # This is a common trick to avoid a full O(n) scan before sorting.
    is_structured = (arr[0] <= arr[n//2] <= arr[-1]) or (arr[0] >= arr[n//2] >= arr[-1])
    
    # 3. THE DECISION
    if is_structured:
        # If it looks like it might be sorted/reverse, let Timsort try.
        # Timsort is $O(n)$ for these cases and stays in "Pure Python" memory.
        return sorted(arr)
    else:
        # It looks messy and it's large: Switch to the NumPy C-Engine.
        return numpy_engine_sort(arr)

# --- Benchmark Runner ---
def run_benchmark():
    sizes = [1000, 10000, 100000, 1000000]
    scenarios = ["ones", "ascending", "random", "descending"]

    print(f"{'Algorithm':<20} {' '.join(f'{s:<10}' for s in sizes)}")

    for scene in scenarios:
        print(f"\n--- Data: {scene} ---")
        
        algos = [
            ("timsort_builtin", lambda a: sorted(a)),
            ("NUMPY_ENGINE", numpy_engine_sort),
            ("PYTHON_HYBRID", python_hybrid_sort)
        ]

        for name, func in algos:
            row = f"{name:<20}"
            for size in sizes:
                if scene == "ones": test_data = [1] * size
                elif scene == "ascending": test_data = list(range(size))
                elif scene == "descending": test_data = list(range(size, 0, -1))
                else: test_data = [random.randint(0, size) for _ in range(size)]

                start = time.perf_counter()
                func(test_data)
                end = time.perf_counter()
                
                row += f"{end - start:<11.4f}"
            print(row)

if __name__ == "__main__":
    run_benchmark()