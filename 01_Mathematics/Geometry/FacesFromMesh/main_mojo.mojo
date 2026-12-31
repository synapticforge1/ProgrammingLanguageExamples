# Rosetta Code: Faces from a mesh - https://rosettacode.org/wiki/Faces_from_a_mesh
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Edges are flat lists of (a, b) pairs.


def rotation_equal(a: List[Int], b: List[Int]) -> Bool:
    var n = len(a)
    for r in range(n):
        var ok = True
        for i in range(n):
            if a[(r + i) % n] != b[i]:
                ok = False
                break
        if ok:
            return True
    return False


def contains(a: List[Int], x: Int) -> Bool:
    for y in a:
        if y == x:
            return True
    return False


# Checks if two perimeters are equal by rotation or reflection.
def perim_equal(p1: List[Int], p2: List[Int]) -> Bool:
    if len(p1) != len(p2):
        return False
    for x in p1:
        if not contains(p2, x):
            return False
    for x in p2:
        if not contains(p1, x):
            return False
    if rotation_equal(p1, p2):
        return True
    var rev: List[Int] = []
    for i in range(len(p2)):
        rev.append(p2[len(p2) - 1 - i])
    return rotation_equal(p1, rev)


def sort_edges(e: List[Int]) -> List[Int]:
    var s = e.copy()
    var n = len(s) // 2
    for i in range(1, n):
        var xa = s[2 * i]
        var xb = s[2 * i + 1]
        var j = i
        while j > 0 and (
            xa < s[2 * (j - 1)] or (xa == s[2 * (j - 1)] and xb < s[2 * (j - 1) + 1])
        ):
            s[2 * j] = s[2 * (j - 1)]
            s[2 * j + 1] = s[2 * (j - 1) + 1]
            j -= 1
        s[2 * j] = xa
        s[2 * j + 1] = xb
    return s^


# Converts a collection of edges into an ordered perimeter sequence; False when the format is invalid.
def edge_to_periphery(src: List[Int], mut p: List[Int]) -> Bool:
    var edges = sort_edges(src)
    p.append(edges[0])
    p.append(edges[1])
    var last = edges[1]
    var left = len(edges) // 2 - 1
    while left > 0:
        var found = False
        for k in range(left):
            var i = edges[2 * (k + 1)]
            var j = edges[2 * (k + 1) + 1]
            var nxt = 0
            if i == last:
                nxt = j
            elif j == last:
                nxt = i
            else:
                continue
            p.append(nxt)
            last = nxt
            for m in range(k, left - 1):
                edges[2 * (m + 1)] = edges[2 * (m + 2)]
                edges[2 * (m + 1) + 1] = edges[2 * (m + 2) + 1]
            left -= 1
            found = True
            break
        if not found:
            return False
    _ = p.pop()
    return True


def face(k: Int) -> List[Int]:
    if k == 0:
        return [1, 11, 7, 11, 1, 7]
    if k == 1:
        return [11, 23, 1, 17, 17, 23, 1, 11]
    if k == 2:
        return [8, 14, 17, 19, 10, 12, 10, 14, 12, 17, 8, 18, 18, 19]
    return [1, 3, 9, 11, 3, 11, 1, 11]


def op(equal: Bool) -> String:
    if equal:
        return "=="
    return "!="


def main():
    print("Perimeter format equality checks:")
    print("  Q", op(perim_equal([8, 1, 3], [1, 3, 8])), "R")
    print("  U", op(perim_equal([18, 8, 14, 10, 12, 17, 19], [8, 14, 10, 12, 17, 19, 18])), "V")

    print("\nEdge to perimeter format translations:")
    var names: List[String] = ["E", "F", "G", "H"]
    for k in range(4):
        var edges = face(k)
        var s = sort_edges(edges)
        var shown = String("{")
        for i in range(len(s) // 2):
            if i > 0:
                shown += ", "
            shown += "(" + String(s[2 * i]) + ", " + String(s[2 * i + 1]) + ")"
        shown += "}"
        print("  " + names[k] + ": " + shown)
        var perim: List[Int] = []
        if edge_to_periphery(edges, perim):
            print("     -> " + String(perim))
        else:
            print("     -> >>>Error! Invalid edge format<<<")
