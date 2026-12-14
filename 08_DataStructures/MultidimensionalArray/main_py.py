# /// script
# dependencies = [
#     "numpy>=2.4.0",
# ]
# ///
# Rosetta Code: Multi-dimensional array - https://rosettacode.org/wiki/Multi-dimensional_array
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.

import numpy as np # type: ignore

if __name__ == "__main__":
    # Using NumPy arrays with order specification
    a = np.array([[1, 2], [3, 4]], order='C')
    print("a:")
    print(a)
    print()
    b = np.array([[1, 2], [3, 4]], order='F')
    print("b:")
    print(b)
    print()
    # Reshape operations
    reshaped_a = a.reshape(-1)
    print("reshaped a:")
    print(reshaped_a)  # [1 2 3 4]
    print()
    reshaped_b = b.reshape(-1)
    print("reshaped b:")
    print(reshaped_b)  # [1 2 3 4]
    print()
    reshaped_b_order_a = b.reshape(-1, order='F')
    print("reshaped b order a:")
    print(reshaped_b_order_a)  # [1 3 2 4]

def reshape(array):
    return array.reshape(-1)

def reshape_order_a(array):
    return array.reshape(-1, order='F')