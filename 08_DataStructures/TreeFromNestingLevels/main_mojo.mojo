# Rosetta Code: Tree from nesting levels - https://rosettacode.org/wiki/Tree_from_nesting_levels
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Nodes live in an arena (parallel lists, -1 = leaf) because Mojo has no recursive list type; Python's pprint (width 9) is reproduced by fmt().


struct Arena(Copyable, Movable):
    var vals: List[Int]
    var kids: List[List[Int]]
    var leaf: List[Bool]

    def __init__(out self):
        self.vals = List[Int]()
        self.kids = List[List[Int]]()
        self.leaf = List[Bool]()

    def add_leaf(mut self, v: Int) -> Int:
        self.vals.append(v)
        self.kids.append(List[Int]())
        self.leaf.append(True)
        return len(self.vals) - 1

    def add_list(mut self, items: List[Int]) -> Int:
        self.vals.append(0)
        self.kids.append(items.copy())
        self.leaf.append(False)
        return len(self.vals) - 1

    def repr(self, n: Int) -> String:
        if self.leaf[n]:
            return String(self.vals[n])
        var s = String("[")
        for i in range(len(self.kids[n])):
            if i > 0:
                s += ", "
            s += self.repr(self.kids[n][i])
        s += "]"
        return s

    def fmt(self, n: Int, indent: Int, allow: Int, mut out: String):
        var r = self.repr(n)
        if (not self.leaf[n]) and len(self.kids[n]) > 0 and r.byte_length() + indent + allow > 9:
            out += "["
            var cnt = len(self.kids[n])
            for i in range(cnt):
                if i > 0:
                    out += ",\n"
                    out += " " * (indent + 1)
                var a = 1
                if i == cnt - 1:
                    a = allow + 1
                self.fmt(self.kids[n][i], indent + 1, a, out)
            out += "]"
        else:
            out += r


# Python's to_tree: returns the index reached; the list built goes in `result`.
def to_tree(x: List[Int], mut arena: Arena, start: Int, depth: Int, mut result: Int) -> Int:
    var index = start
    var so_far = List[Int]()
    while index < len(x):
        var this = x[index]
        if this == depth:
            so_far.append(arena.add_leaf(this))
        elif this > depth:
            var deeper = 0
            index = to_tree(x, arena, index, depth + 1, deeper)
            so_far.append(deeper)
        else:
            index -= 1
            break
        index += 1
    result = arena.add_list(so_far)
    return index


def main():
    var exercises = List[List[Int]]()
    exercises.append([])
    exercises.append([1, 2, 4])
    exercises.append([3, 1, 3, 1])
    exercises.append([1, 2, 3, 1])
    exercises.append([3, 2, 1, 3])
    exercises.append([3, 3, 3, 1, 1, 3, 3, 3])
    for e in range(len(exercises)):
        var arena = Arena()
        var flat = exercises[e].copy()
        var items = List[Int]()
        for v in flat:
            items.append(arena.add_leaf(v))
        var flat_node = arena.add_list(items)
        var nest = 0
        _ = to_tree(flat, arena, 0, 1, nest)
        print(arena.repr(flat_node), "NESTS TO:", arena.repr(nest))
        var text = String()
        arena.fmt(nest, 0, 0, text)
        print(" OR", text.replace("\n", "\n    "))
        print()
