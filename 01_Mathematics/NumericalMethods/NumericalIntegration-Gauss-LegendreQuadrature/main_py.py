# /// script
# dependencies = [
#     "numpy>=2.4.0",
# ]
# ///

import numpy as np # type: ignore

def gauss_legendre_integrate(func, domain, deg):
    x, w = np.polynomial.legendre.leggauss(deg)
    s = (domain[1] - domain[0]) / 2
    a = (domain[1] + domain[0]) / 2
    return np.sum(s * w * func(s * x + a))

if __name__ == "__main__":
    for d in range(3, 10):
        result = gauss_legendre_integrate(np.exp, [-3, 3], d)
        # .10g rounds to 10 significant digits
        print(f"{d}   {result:.10g}")