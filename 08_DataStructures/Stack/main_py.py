# Rosetta Code: Stack - https://rosettacode.org/wiki/Stack
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Changed (D5): Python 3 syntax (raise IndexError(...), __bool__) and a demonstration of push, pop and empty added.
class Stack:
    def __init__(self):
        self._first = None
    def __bool__(self):
        return self._first is not None 
    def append(self, value):
        self._first = (value, self._first)
    def pop(self):
        if self._first is None:
            raise IndexError("pop from empty stack")
        value, self._first = self._first
        return value

stack = Stack()
print("empty:", "false" if stack else "true")
for v in (1, 2, 3):
    stack.append(v)
    print("push", v)
print("empty:", "false" if stack else "true")
while stack:
    print("pop", stack.pop())
print("empty:", "false" if stack else "true")
