# Rosetta Code: Polynomial long division - https://rosettacode.org/wiki/Polynomial_long_division
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script


def degree(mut poly: List[Float64]) -> Int:
    while len(poly) > 0 and poly[len(poly) - 1] == 0.0:
        _ = poly.pop()  # normalize
    return len(poly) - 1


def poly_div(n: List[Int], divisor: List[Int]) raises -> Tuple[List[Float64], List[Float64]]:
    var N = [Float64(x) for x in n]
    var D = [Float64(x) for x in divisor]
    var dD = degree(D)
    var dN = degree(N)
    if dD < 0:
        raise Error("division by zero")
    var q: List[Float64] = [0.0]
    if dN >= dD:
        q = List[Float64](length=dN, fill=0.0)
        while dN >= dD:
            var d = List[Float64](length=dN - dD, fill=0.0)
            d.extend(D.copy())
            var mult = N[len(N) - 1] / d[len(d) - 1]
            q[dN - dD] = mult
            for i in range(len(d)):
                d[i] *= mult
            for i in range(len(d)):
                N[i] -= d[i]
            dN = degree(N)
    return q^, N^


def main() raises:
    print("POLYNOMIAL LONG DIVISION")
    var N: List[Int] = [-42, 0, -12, 1]
    var D: List[Int] = [-3, 1, 0, 0]
    print("  ", N, " / ", D, " =", sep="")
    # Note (Mojo 1.2): "var q, r = poly_div(N, D)" does not compile (a List is not copied implicitly), so the tuple is kept whole and indexed.
    var result = poly_div(N, D)
    print(" ", result[0], " remainder ", result[1], sep="")
