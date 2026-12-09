# /// script
# dependencies = [
#     "numpy>=2.4.0",
# ]
# ///

from numpy import matrix,linalg # type: ignore

if __name__=="__main__":
    A = matrix([[3, 0], [4, 5]])
    U, Sigma, VT = linalg.svd(A)
    print("U Factor:")
    print(U)
    print("\nSingular Values:")
    print(Sigma)
    print("\nVT Factor:")
    print(VT)