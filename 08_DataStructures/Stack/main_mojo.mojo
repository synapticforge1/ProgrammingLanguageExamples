# Rosetta Code: Stack - https://rosettacode.org/wiki/Stack
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Differs from main_py.py: the stack is a List-backed struct (a linked pair chain needs pointers), and an empty pop raises an Error.


struct Stack(Copyable, Movable):
    var items: List[Int]

    def __init__(out self):
        self.items = List[Int]()

    def is_empty(self) -> Bool:
        return len(self.items) == 0

    def push(mut self, value: Int):
        self.items.append(value)

    def pop(mut self) raises -> Int:
        if len(self.items) == 0:
            raise Error("pop from empty stack")
        return self.items.pop()


def show_empty(stack: Stack):
    print("empty:", "true" if stack.is_empty() else "false")


def main() raises:
    var stack = Stack()
    show_empty(stack)
    for v in range(1, 4):
        stack.push(v)
        print("push", v)
    show_empty(stack)
    while not stack.is_empty():
        print("pop", stack.pop())
    show_empty(stack)
