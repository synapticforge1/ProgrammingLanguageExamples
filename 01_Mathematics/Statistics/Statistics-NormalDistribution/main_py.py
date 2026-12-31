# /// script
# dependencies = [
#     "numpy>=2.4.0",
#     "scipy>=1.16.3",
# ]
# ///
# Rosetta Code: Statistics/Normal distribution - https://rosettacode.org/wiki/Statistics/Normal_distribution
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Changed (D29): the values come from the shared minstd generator (state starts at 1, state = state * 48271 mod 2147483647, u = state / 2147483647) instead of np.random.normal. Box-Muller turns each pair u1, u2 into two values: mean + r * cos(2 pi u2), then mean + r * sin(2 pi u2), with r = stddev * sqrt(-2 ln u1).
# Changed (D74): mean, stddev, max and min print with 9 decimals instead of all digits; later ones depend on the order of the additions and on the math library.
# Native support: random.gauss and random.normalvariate in the standard library, np.random.normal in NumPy.

import math

import numpy as np # type: ignore
from scipy import stats # type: ignore

def normal_values(mean, stddev, size):
    state = 1

    def uniform():
        nonlocal state
        state = state * 48271 % 2147483647
        return state / 2147483647  # never 0, so the logarithm is safe

    data = []
    while len(data) < size:
        r = stddev * math.sqrt(-2 * math.log(uniform()))
        angle = 2 * math.pi * uniform()
        data.append(mean + r * math.cos(angle))
        data.append(mean + r * math.sin(angle))
    return np.array(data[:size])

def main():
    mean = 50
    stddev = 4
    size = 100000
    
    data = normal_values(mean, stddev, size)

    mn = np.mean(data)
    sd = np.std(data)

    print(f"Sample mean = {mn:.9f}; Stddev = {sd:.9f}; max = {np.max(data):.9f}; min = {np.min(data):.9f} for {size} values")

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
