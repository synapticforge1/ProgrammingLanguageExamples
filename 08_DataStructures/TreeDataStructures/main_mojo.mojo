# Rosetta Code: Tree datastructures - https://rosettacode.org/wiki/Tree_datastructures
# Transliterated from main_rs.rs (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Nodes are parallel lists linked by index (children hold node indexes); pprint's width-25 layout is done by hand.

comptime WIDTH = 25


struct Nest(Copyable, Movable):
    var names: List[String]
    var kids: List[List[Int]]

    def __init__(out self):
        self.names = List[String]()
        self.kids = List[List[Int]]()

    def add(mut self, name: String) -> Int:
        self.names.append(name)
        self.kids.append(List[Int]())
        return len(self.names) - 1

    def add_child(mut self, parent: Int, name: String):
        var i = self.add(name)
        self.kids[parent].append(i)

    def repr(self, n: Int) -> String:
        return "('" + self.names[n] + "', " + self.repr_list(self.kids[n]) + ")"

    def repr_list(self, ch: List[Int]) -> String:
        var s = String("[")
        for i in range(len(ch)):
            if i > 0:
                s += ", "
            s += self.repr(ch[i])
        s += "]"
        return s

    def pprint(self, n: Int, indent: Int, allow: Int) -> String:
        var r = self.repr(n)
        if r.byte_length() + indent + allow <= WIDTH:
            return r
        return (
            "('" + self.names[n] + "',\n" + spaces(indent + 1)
            + self.pprint_list(self.kids[n], indent + 1, allow + 1) + ")"
        )

    def pprint_list(self, ch: List[Int], indent: Int, allow: Int) -> String:
        var r = self.repr_list(ch)
        if r.byte_length() + indent + allow <= WIDTH:
            return r
        var s = String("[")
        var last = len(ch) - 1
        for i in range(len(ch)):
            if i > 0:
                s += ",\n" + spaces(indent + 1)
            s += self.pprint(ch[i], indent + 1, allow + 1 if i == last else 1)
        s += "]"
        return s

    def equals(self, a: Int, other: Nest, b: Int) -> Bool:
        if self.names[a] != other.names[b]:
            return False
        if len(self.kids[a]) != len(other.kids[b]):
            return False
        for i in range(len(self.kids[a])):
            if not self.equals(self.kids[a][i], other, other.kids[b][i]):
                return False
        return True


def spaces(n: Int) -> String:
    var s = String("")
    for _ in range(n):
        s += " "
    return s


struct Indent(Copyable, Movable):
    var levels: List[Int]
    var names: List[String]

    def __init__(out self):
        self.levels = List[Int]()
        self.names = List[String]()

    def from_nest(mut self, nest: Nest, n: Int, level: Int):
        self.levels.append(level)
        self.names.append(nest.names[n])
        for i in range(len(nest.kids[n])):
            self.from_nest(nest, nest.kids[n][i], level + 1)

    def print(self):
        var items = List[String]()
        for i in range(len(self.names)):
            items.append("(" + String(self.levels[i]) + ", '" + self.names[i] + "')")
        var one = String("[")
        for i in range(len(items)):
            if i > 0:
                one += ", "
            one += items[i]
        one += "]"
        if one.byte_length() <= WIDTH:
            print(one)
            return
        var s = String("[")
        for i in range(len(items)):
            if i > 0:
                s += ",\n "
            s += items[i]
        s += "]"
        print(s)

    # Rebuild a nest tree; returns the next unread position.
    def to_nest_rec(self, mut nest: Nest, parent: Int, var pos: Int, level: Int) -> Int:
        while pos < len(self.names) and self.levels[pos] == level + 1:
            nest.add_child(parent, self.names[pos])
            var child = nest.kids[parent][len(nest.kids[parent]) - 1]
            pos = self.to_nest_rec(nest, child, pos + 1, level + 1)
        return pos

    def to_nest(self) -> Nest:
        var nest = Nest()
        var root = nest.add(self.names[0])
        _ = self.to_nest_rec(nest, root, 1, 0)
        return nest^


def main() raises:
    var nest = Nest()
    var root = nest.add("RosettaCode")
    nest.add_child(root, "rocks")
    nest.add_child(root, "mocks")
    nest.add_child(nest.kids[root][0], "code")
    nest.add_child(nest.kids[root][0], "comparison")
    nest.add_child(nest.kids[root][0], "wiki")
    nest.add_child(nest.kids[root][1], "trolling")

    print("Start Nest format:")
    print(nest.pprint(root, 0, 0))

    print("\n... To Indent format:")
    var ind = Indent()
    ind.from_nest(nest, root, 0)
    ind.print()

    print("\n... To Nest format:")
    var back = ind.to_nest()
    print(back.pprint(0, 0, 0))

    if not nest.equals(root, back, 0):
        print("Whoops round-trip issues")
