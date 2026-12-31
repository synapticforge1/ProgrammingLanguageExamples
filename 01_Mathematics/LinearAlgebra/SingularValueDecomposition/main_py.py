# /// script
# dependencies = [
#     "numpy>=2.4.0",
# ]
# ///
# Rosetta Code: Singular value decomposition - https://rosettacode.org/wiki/Singular_value_decomposition
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Changed (D74): every value is rounded to 14 significant digits (fmt), because the last digits depend on the math library. Changed: the output is a bracketed list per row, a second (3 x 2) matrix shows the rectangular case, and the signs are fixed to one convention so every language agrees: singular values descending, the first component of each column of U larger than 1e-9 in size is positive (the same column of V flips with it).

from numpy import matrix, linalg, array # type: ignore

def fmt(x):
    return repr(float(f"{float(x):.14g}"))

def row(r):
    return "[" + ", ".join(fmt(x) for x in r) + "]"

if __name__=="__main__":
    for idx, data in enumerate([[[3, 0], [4, 5]], [[1, 2], [4, 5], [5, 3]]]):
        if idx > 0:
            print()
        A = matrix(data)
        U, Sigma, VT = linalg.svd(A, full_matrices=False)
        U = array(U)
        VT = array(VT)
        for k in range(len(Sigma)):
            first = next(x for x in U[:, k] if abs(x) > 1e-9)
            if first < 0:
                U[:, k] = -U[:, k]
                VT[k, :] = -VT[k, :]
        print(f"A ({A.shape[0]} x {A.shape[1]}):")
        for r in data:
            print(row(r))
        print("\nU Factor:")
        for r in U:
            print(row(r))
        print("\nSingular Values:")
        print(row(Sigma))
        print("\nVT Factor:")
        for r in VT:
            print(row(r))
        err = abs(U * Sigma @ VT - array(data)).max()
        print("\nU * Sigma * VT reproduces A:", "yes" if err < 1e-12 else "no")
