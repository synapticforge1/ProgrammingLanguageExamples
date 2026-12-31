# /// script
# dependencies = [
#     "numpy>=2.4.0",
# ]
# ///
# Rosetta Code: Polynomial regression - https://rosettacode.org/wiki/Polynomial_regression
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.

import numpy as np # type: ignore

x = np.array([0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10])
y = np.array([1, 6, 17, 34, 57, 86, 121, 162, 209, 262, 321])

coeffs = np.polyfit(x, y, 2)

formatted_list = [f"{c:.1f}" for c in coeffs]
# Added the prefix string here
print(f"Coefficients (High to Low): [{', '.join(formatted_list)}]")
print(f"Equation: {coeffs[0]:.1f}x^2 + {coeffs[1]:.1f}x + {coeffs[2]:.1f}")