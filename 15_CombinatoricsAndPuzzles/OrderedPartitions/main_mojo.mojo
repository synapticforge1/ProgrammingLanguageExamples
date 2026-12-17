# Rosetta Code: Ordered partitions - https://rosettacode.org/wiki/Ordered_partitions
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script


struct Split(Copyable, Movable):
    var chosen: List[Int]
    var rest: List[Int]

    def __init__(out self, var chosen: List[Int], var rest: List[Int]):
        self.chosen = chosen^
        self.rest = rest^


def choose(xs: List[Int], m: Int) -> List[Split]:
    """All ways to pick m items (in order) from xs, with the remaining items."""
    var out: List[Split] = []
    var n = len(xs)
    if m == 0:
        out.append(Split([], xs.copy()))
        return out^
    if n == m:
        out.append(Split(xs.copy(), []))
        return out^
    var tail: List[Int] = []
    for i in range(1, n):
        tail.append(xs[i])
    for s in choose(tail, m - 1):
        var c: List[Int] = [xs[0]]
        for v in s.chosen:
            c.append(v)
        out.append(Split(c^, s.rest.copy()))
    for s in choose(tail, m):
        var r: List[Int] = [xs[0]]
        for v in s.rest:
            r.append(v)
        out.append(Split(s.chosen.copy(), r^))
    return out^


def go(s: List[Int], ys: List[Int], k: Int) -> List[List[List[Int]]]:
    var out: List[List[List[Int]]] = []
    if k == len(ys):
        var empty: List[List[Int]] = []
        out.append(empty^)
        return out^
    for sp in choose(s, ys[k]):
        for r in go(sp.rest, ys, k + 1):
            var p: List[List[Int]] = [sp.chosen.copy()]
            for part in r:
                p.append(part.copy())
            out.append(p^)
    return out^


def partitions(xs: List[Int]) -> List[List[List[Int]]]:
    var n = 0
    for x in xs:
        n += x
    var s: List[Int] = []
    for i in range(1, n + 1):
        s.append(i)
    return go(s, xs, 0)


def show_list(xs: List[Int]) -> String:
    var r = String("[")
    for i in range(len(xs)):
        if i > 0:
            r += ", "
        r += String(xs[i])
    return r + "]"


def main() raises:
    print("Tests of the partitions function:")
    var tests: List[List[Int]] = [[2, 0, 2], [1, 1, 1]]
    for t in tests:
        print()
        print("partitions(" + show_list(t) + ") -> ")
        print()
        for p in partitions(t):
            var line = String("    [")
            for i in range(len(p)):
                if i > 0:
                    line += ", "
                line += show_list(p[i])
            print(line + "]")
