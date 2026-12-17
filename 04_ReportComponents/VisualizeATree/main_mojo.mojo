# Rosetta Code: Visualize a tree - https://rosettacode.org/wiki/Visualize_a_tree
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script


# A tree is a flat arena of nodes: a leaf holds a number, an inner node holds the arena indexes of its children.
struct Node(Copyable, Movable):
    var is_leaf: Bool
    var value: Int
    var kids: List[Int]

    def __init__(out self, value: Int):
        self.is_leaf = True
        self.value = value
        self.kids = List[Int]()

    def __init__(out self, kids: List[Int]):
        self.is_leaf = False
        self.value = 0
        self.kids = kids.copy()


def leaf(mut arena: List[Node], v: Int) -> Int:
    arena.append(Node(v))
    return len(arena) - 1


def tup(mut arena: List[Node], kids: List[Int]) -> Int:
    arena.append(Node(kids))
    return len(arena) - 1


def flat(arena: List[Node], i: Int) -> String:
    if arena[i].is_leaf:
        return String(arena[i].value)
    var s = String("(")
    for k in range(len(arena[i].kids)):
        if k > 0:
            s += ", "
        s += flat(arena, arena[i].kids[k])
    return s + ")"


# A tuple prints "(", its elements one per line at one column further in, and ")".
def pprint(arena: List[Node], i: Int, indent: Int) -> String:
    if arena[i].is_leaf:
        return String(arena[i].value)
    var s = String("(")
    for k in range(len(arena[i].kids)):
        if k > 0:
            s += ",\n" + String(" ") * (indent + 1)
        s += pprint(arena, arena[i].kids[k], indent + 1)
    return s + ")"


def main():
    var a = List[Node]()
    var roots = List[Int]()

    # (1, 2, 3, 4, 5, 6, 7, 8)
    var t1 = List[Int]()
    for n in range(1, 9):
        t1.append(leaf(a, n))
    roots.append(tup(a, t1))

    # (1, ((2, 3), (4, (5, ((6, 7), 8)))))
    var p23 = tup(a, [leaf(a, 2), leaf(a, 3)])
    var p67 = tup(a, [leaf(a, 6), leaf(a, 7)])
    var p678 = tup(a, [p67, leaf(a, 8)])
    var p5 = tup(a, [leaf(a, 5), p678])
    var p4 = tup(a, [leaf(a, 4), p5])
    var p234 = tup(a, [p23, p4])
    roots.append(tup(a, [leaf(a, 1), p234]))

    # ((((1, 2), 3), 4), 5, 6, 7, 8)
    var q12 = tup(a, [leaf(a, 1), leaf(a, 2)])
    var q123 = tup(a, [q12, leaf(a, 3)])
    var q1234 = tup(a, [q123, leaf(a, 4)])
    var t3 = List[Int]()
    t3.append(q1234)
    for n in range(5, 9):
        t3.append(leaf(a, n))
    roots.append(tup(a, t3))

    for r in range(len(roots)):
        print("\nTree " + flat(a, roots[r]) + " can be pprint'd as:")
        print(pprint(a, roots[r], 0))
