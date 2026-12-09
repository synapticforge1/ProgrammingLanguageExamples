# /// script
# dependencies = [
#     "numpy>=2.4.0",
#     "scipy>=1.16.3",
# ]
# ///

import numpy as np # type: ignore
from scipy import stats # type: ignore

def main():
    mean = 50
    stddev = 4
    size = 100000
    
    data = np.random.normal(mean, stddev, size)

    mn = np.mean(data)
    sd = np.std(data)

    print(f"Sample mean = {mn}; Stddev = {sd}; max = {np.max(data)}; min = {np.min(data)} for {size} values")

    # Histogram calculation
    bin_count = 50
    min_val = np.min(data)
    max_val = np.max(data)
    bin_width = (max_val - min_val) / bin_count
    bins = np.zeros(bin_count)

    for value in data:
        bin_index = min(int((value - min_val) / bin_width), bin_count - 1)
        bins[bin_index] += 1

    print("Histogram data:")
    for index, count in enumerate(bins):
        bin_start = min_val + index * bin_width
        bin_end = bin_start + bin_width
        print(f"Bin {index + 1}: [{bin_start:.2f}, {bin_end:.2f}] Count: {int(count)}")

if __name__ == "__main__":
    main()

