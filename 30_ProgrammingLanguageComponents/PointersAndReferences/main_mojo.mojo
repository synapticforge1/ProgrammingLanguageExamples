# Rosetta Code: Pointers and references - https://rosettacode.org/wiki/Pointers_and_references
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Note: Mojo values are copied on assignment (no shared object references like Python), so the pointer and alias
# parts use Mojo's own Pointer[T, origin] (made with Pointer(to=x), read and written with p[]). Identity of two
# names is tested by comparing pointers. A List of function values does not compile, so the function the Python
# appends to a list is called directly. Nothing prints an address.


struct Bar(Copyable):
    var value: Int

    def __init__(out self, initializer: Int = 0):
        self.value = initializer


struct Cell(Copyable):
    var value: Int

    def __init__(out self, value: Int):
        self.value = value


def a(fmt: Optional[String]):
    var f = String("%s")
    if fmt:
        f = fmt.value()
    print(f)


def main() raises:
    var d = Bar(10)
    print(d.value)
    # Test if two names refer to the same object: compare pointers
    var s = String("foo")
    var t = String("bar")
    if Pointer(to=s) == Pointer(to=t):
        pass
    a(String("foo"))

    # A pointer to a cell (both cells live in one list so the pointer type, with its origin, stays the same)
    var cells: List[Cell] = [Cell(3), Cell(7)]
    var pointer = Pointer(to=cells[0])
    print("var = {}, *pointer = {}".format(cells[0].value, pointer[].value))
    pointer[].value = 42
    print("after *pointer = 42: var = {}".format(cells[0].value))
    pointer = Pointer(to=cells[1])
    print("pointer rebound to other: *pointer = {}".format(pointer[].value))
    # Offset into an array: element 4 of [1, 2, 3, 7]
    var array: List[Int] = [1, 2, 3, 7]
    var elem = Pointer(to=array[3])
    print("element 4 through an array pointer: {}".format(elem[]))
    # Two names for one object see the same change
    var x = Cell(0)
    var alias_x = Pointer(to=x)
    x.value = 5
    print("alias of an object sees the change: {}".format(alias_x[].value))
    # A list alias shares storage; a copy does not
    var arr: List[Int] = [1, 2, 3]
    var alias_arr = Pointer(to=arr)
    arr[0] = 99
    var copied = arr.copy()
    arr[1] = 77
    print("arr = {}, alias = {}, copy = {}".format(" ".join(arr), " ".join(alias_arr[]), " ".join(copied)))
    var nothing: Optional[Pointer[Int, origin_of(arr)]] = None
    print("pointer is null: {}".format("true" if nothing is None else "false"))
