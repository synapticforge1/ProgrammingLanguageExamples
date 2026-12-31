# Rosetta Code: Determinant and permanent - https://rosettacode.org/wiki/Determinant_and_permanent
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Mojo has no nested recursive defs, so the Johnson-Trotter generator is a struct whose permute method recurses;
# String(Float64) gives the shortest form with ".0" on a whole number, like Python's repr.


struct Perms(Copyable, Movable):
    var p: List[Int]  # permutation
    var q: List[Int]  # inverse permutation
    var d: List[Int]  # direction = 1 or -1
    var sign: Int
    var perms: List[List[Int]]
    var signs: List[Int]

    def __init__(out self, n: Int):
        self.p = []
        self.q = []
        self.d = []
        for i in range(n):
            self.p.append(i)
            self.q.append(i)
            self.d.append(-1)
        self.sign = 1
        self.perms = []
        self.signs = []

    def permute(mut self, k: Int):
        if k >= len(self.p):
            self.perms.append(self.p.copy())
            self.signs.append(self.sign)
            self.sign *= -1
            return
        self.permute(k + 1)
        for _ in range(k):
            var qk = self.q[k]
            var dk = self.d[k]
            var z = self.p[qk + dk]
            self.p[qk] = z
            self.p[qk + dk] = k
            self.q[z] = qk
            self.q[k] = qk + dk
            self.permute(k + 1)
        self.d[k] *= -1


def johnson_trotter(n: Int) -> Perms:
    var t = Perms(n)
    t.permute(0)
    return t^


def determinant(m: List[List[Float64]]) -> Float64:
    var t = johnson_trotter(len(m))
    var total = 0.0
    for i in range(len(t.perms)):
        var prod = 1.0
        for j in range(len(t.perms[i])):
            prod *= m[j][t.perms[i][j]]
        total += Float64(t.signs[i]) * prod
    return total


def permanent(m: List[List[Float64]]) -> Float64:
    var t = johnson_trotter(len(m))
    var total = 0.0
    for i in range(len(t.perms)):
        var prod = 1.0
        for j in range(len(t.perms[i])):
            prod *= m[j][t.perms[i][j]]
        total += prod
    return total


def main():
    var matrices: List[List[List[Float64]]] = [
        [[1.0]],
        [[1.0, 2.0], [3.0, 4.0]],
        [[2.0, 9.0, 4.0], [7.0, 5.0, 3.0], [6.0, 1.0, 8.0]],
        [[1.0, 2.0, 3.0, 4.0], [4.0, 5.0, 6.0, 7.0], [7.0, 8.0, 9.0, 10.0], [10.0, 11.0, 12.0, 13.0]],
    ]
    for i in range(len(matrices)):
        print("m" + String(len(matrices[i])) + " -> ")
        print("  determinant = " + String(determinant(matrices[i])))
        print("  permanent   = " + String(permanent(matrices[i])) + "\n")
