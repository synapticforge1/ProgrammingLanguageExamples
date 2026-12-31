# Rosetta Code: Chebyshev coefficients - https://rosettacode.org/wiki/Chebyshev_coefficients
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Changed (D74): the last column was approx - f in the %.2e form; it now checks |approx - f| < 1e-12, because the digits of the difference (up to 4.7e-13) depend on the rounding of the math library.
import math

def test_func(x):
    return math.cos(x)

def mapper(x, min_x, max_x, min_to, max_to):
    return (x - min_x) / (max_x - min_x) * (max_to - min_to) + min_to

def cheb_coef(func, n, min_val, max_val):
    coef = [0.0] * n
    for i in range(n):
        # Nodes are calculated on the interval [-1, 1] then mapped to [min, max]
        node = math.cos(math.pi * (i + 0.5) / n)
        f = func(mapper(node, -1, 1, min_val, max_val)) * 2 / n
        for j in range(n):
            coef[j] += f * math.cos(math.pi * j * (i + 0.5) / n)
    return coef

def cheb_approx(x, n, min_val, max_val, coef):
    x_mapped = mapper(x, min_val, max_val, -1, 1)
    
    if n == 0: return 0
    if n == 1: return coef[0] / 2
    
    p0 = 1.0            # T_0(x)
    p1 = x_mapped       # T_1(x)
    res = (coef[0] / 2) + (coef[1] * p1)

    two_x = 2 * x_mapped
    for i in range(2, n):
        p2 = two_x * p1 - p0
        res += coef[i] * p2
        p0, p1 = p1, p2
        
    return res

if __name__=="__main__":
    N, min_v, max_v = 10, 0, 1
    c = cheb_coef(test_func, N, min_v, max_v)
    
    print("Approximation:\n\t x \t func(x) \t approx \t |diff| < 1e-12")
    for i in range(21):
        x = mapper(i, 0.0, 20.0, min_v, max_v)
        f, approx = test_func(x), cheb_approx(x, N, min_v, max_v, c)
        print("\t%.3f \t%.10f \t%.10f \t%s" % (x, f, approx, "yes" if abs(approx - f) < 1e-12 else "no"))
