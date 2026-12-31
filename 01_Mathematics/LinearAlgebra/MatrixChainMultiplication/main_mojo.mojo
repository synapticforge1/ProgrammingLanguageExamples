# Rosetta Code: Matrix chain multiplication - https://rosettacode.org/wiki/Matrix_chain_multiplication
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script

# All ways to put the parentheses on n matrices numbered from k (main_py.py's parens).
def aux(n: Int, k: Int) -> List[String]:
    var r: List[String] = []
    if n == 1:
        r.append(String(k))
    elif n == 2:
        r.append("[" + String(k) + ", " + String(k + 1) + "]")
    else:
        for i in range(1, n):
            var us = aux(i, k)
            var vs = aux(n - i, k + i)
            for u in us:
                for v in vs:
                    r.append("[" + u + ", " + v + "]")
    return r^


def order(s: List[List[Int]], i: Int, j: Int) -> String:
    if i == j:
        return String(chr(i + 65))
    var k = s[i][j]
    return "(" + order(s, i, k) + order(s, k + 1, j) + ")"


def run(dims: List[Int]):
    var n = len(dims) - 1
    var m: List[List[Int]] = []
    var s: List[List[Int]] = []
    for _ in range(n):
        var row_m: List[Int] = []
        var row_s: List[Int] = []
        for _ in range(n):
            row_m.append(0)
            row_s.append(0)
        m.append(row_m^)
        s.append(row_s^)
    for length in range(1, n):
        for i in range(n - length):
            var j = i + length
            m[i][j] = 2147483647
            for k in range(i, j):
                var cost = m[i][k] + m[k + 1][j] + dims[i] * dims[k + 1] * dims[j + 1]
                if cost < m[i][j]:
                    m[i][j] = cost
                    s[i][j] = k
    print("Dims  : ", end="")
    print(String(dims))
    print("Order : " + order(s, 0, n - 1))
    print("Cost  : " + String(m[0][n - 1]))
    print("")


def main():
    for u in aux(4, 0):
        print(u)
    print("")
    run([5, 6, 3, 1])
    run([1, 5, 25, 30, 100, 70, 2, 1, 100, 250, 1, 1000, 2])
    run([1000, 1, 500, 12, 1, 700, 2500, 3, 2, 5, 14, 10])
