# Rosetta Code: Pointers and references - https://rosettacode.org/wiki/Pointers_and_references
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Changed: appended a pointer, alias and copy demonstration whose values are printed (no addresses), so the output shows what references reach.
# Bind a literal string object to a name:
a = "foo"
# Bind an empty list to another name:
b = []
# Classes are "factories" for creating new objects: invoke class name as a function:
class Foo(object):
    pass
c = Foo()
# Again, but with optional initialization:
class Bar(object):
    def __init__(self, initializer = None):
        # "initializer is an arbitrary identifier, and "None" is an arbitrary default value
        if initializer is not None:
           self.value = initializer
d = Bar(10)
print(d.value)
# Test if two names are references to the same object:
if a is b: pass
# Alternatively:
if id(a) == id(b): pass
# Re-bind a previous used name to a function:
def a(fmt, *args):
    if fmt is None:
        fmt = "%s"
    print(fmt % (args))
# Append reference to a list:
b.append(a)
# Unbind a reference:
del(a)
# Call (anymous function object) from inside a list
b[0]("foo")  # Note that the function object we original bound to the name "a" continues to exist
             # even if its name is unbound or rebound to some other object.

# A reference to a cell stands in for a pointer: reads and writes go through the reference
class Cell(object):
    def __init__(self, value):
        self.value = value
var = Cell(3)
other = Cell(7)
pointer = var
print("var = %d, *pointer = %d" % (var.value, pointer.value))
pointer.value = 42
print("after *pointer = 42: var = %d" % var.value)
pointer = other
print("pointer rebound to other: *pointer = %d" % pointer.value)
# Offset into an array: element 4 of [1, 2, 3, 7]
array = [1, 2, 3, 7]
print("element 4 through an array pointer: %d" % array[3])
# Two names for one object see the same change
x = Cell(0)
alias = x
x.value = 5
print("alias of an object sees the change: %d" % alias.value)
# A list alias shares storage; a copy does not
arr = [1, 2, 3]
alias = arr
arr[0] = 99
copied = list(arr)
arr[1] = 77
print("arr = %s, alias = %s, copy = %s" % (" ".join(map(str, arr)), " ".join(map(str, alias)), " ".join(map(str, copied))))
pointer = None
print("pointer is null: %s" % ("true" if pointer is None else "false"))
