# Rosetta Code: Singly-linked list/Traversal - https://rosettacode.org/wiki/Singly-linked_list/Traversal
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Note: the nodes are parallel lists linked by index (-1 = end), since Mojo 1.2 has no simple recursive node type.


struct LinkedList(Copyable, Movable):
    var values: List[String]
    var nexts: List[Int]
    var head: Int

    def __init__(out self):
        self.values = List[String]()
        self.nexts = List[Int]()
        self.head = -1

    def push_front(mut self, value: String):
        self.values.append(value)
        self.nexts.append(self.head)
        self.head = len(self.values) - 1

    def join(self, sep: String) -> String:
        var out = String()
        var node = self.head
        while node != -1:
            if out.byte_length() > 0:
                out += sep
            out += self.values[node]
            node = self.nexts[node]
        return out^


def main():
    var words: List[String] = ["nymph", "waltz", "quick", "vex", "fjords", "big"]
    var lst = LinkedList()
    for w in words:
        lst.push_front(w)
    print(lst.join(" -> "))
