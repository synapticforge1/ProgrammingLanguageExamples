# Rosetta Code: Singly-linked list/Element insertion - https://rosettacode.org/wiki/Singly-linked_list/Element_insertion
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Nodes live in parallel lists linked by index (-1 = none), since Mojo 1.2 has no simple recursive node type.


struct Chain(Copyable, Movable):
    var values: List[String]
    var nexts: List[Int]
    var head: Int

    def __init__(out self):
        self.values = List[String]()
        self.nexts = List[Int]()
        self.head = -1

    def add_node(mut self, item: String, nxt: Int) -> Int:
        self.values.append(item)
        self.nexts.append(nxt)
        return len(self.values) - 1

    def insert_after(mut self, at: String, item: String) raises:
        var cur = self.head
        while cur != -1:
            if self.values[cur] == at:
                var created = self.add_node(item, self.nexts[cur])
                self.nexts[cur] = created
                return
            cur = self.nexts[cur]
        raise Error(at + " not found")

    def show(self):
        var out = String()
        var cur = self.head
        var first = True
        while cur != -1:
            if not first:
                out += " -> "
            out += self.values[cur]
            first = False
            cur = self.nexts[cur]
        print(out)


def main() raises:
    var chain = Chain()
    var b = chain.add_node("B", -1)
    chain.head = chain.add_node("A", b)
    chain.show()
    chain.insert_after("A", "C")  # insert C following A
    chain.show()
    chain.insert_after("B", "D")  # insert D following the last element
    chain.show()
