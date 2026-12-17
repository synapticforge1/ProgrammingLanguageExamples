# Rosetta Code: Singly-linked list/Element definition - https://rosettacode.org/wiki/Singly-linked_list/Element_definition
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Nodes live in parallel lists (value, next) linked by index, with -1 meaning "no node": a
# self-referencing struct is awkward in Mojo 1.2.


struct LinkedList(Copyable, Movable):
    var values: List[Int]
    var nexts: List[Int]
    var head: Int
    var tail: Int

    def __init__(out self):
        self.values = List[Int]()
        self.nexts = List[Int]()
        self.head = -1
        self.tail = -1

    def append(mut self, item: Int):
        var node = len(self.values)
        self.values.append(item)
        self.nexts.append(-1)
        if self.head == -1:
            self.head = node
        else:
            self.nexts[self.tail] = node
        self.tail = node

    def show(self):
        var out = String()
        var cursor = self.head
        while cursor != -1:
            if out.byte_length() > 0:
                out += " -> "
            out += String(self.values[cursor])
            cursor = self.nexts[cursor]
        print(out)


def main():
    var lst = LinkedList()
    for n in [1, 2, 3]:
        lst.append(n)
    lst.show()
    lst.values[lst.nexts[lst.head]] = 20  # the data member is mutable
    lst.show()
    lst.nexts[lst.head] = lst.nexts[lst.nexts[lst.head]]  # so is the link: unlink the middle element
    lst.show()
