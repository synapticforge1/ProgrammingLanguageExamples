# Rosetta Code: Pragmatic directives - https://rosettacode.org/wiki/Pragmatic_directives
# Transliterated from main_rs.rs (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Mojo has no #pragma and no packed structs (D73): its directives are decorators (@always_inline, @no_inline,
# @deprecated, @staticmethod, @fieldwise_init) and compile-time constructs (comptime if, comptime assert).
# For Rust's #[repr(C, packed)] the closest honest thing is the sum of the field sizes, which is what packing gives.
from std.sys import size_of


struct Padded(Copyable):
    var c: UInt8
    var i: UInt32

    @always_inline
    def __init__(out self, c: UInt8, i: UInt32):
        self.c = c
        self.i = i


@no_inline
def add(a: Int, b: Int) -> Int:
    return a + b


@always_inline
def sub(a: Int, b: Int) -> Int:
    return a - b


@deprecated("use add")
def old_add(a: Int, b: Int) -> Int:
    return a + b


struct Util:
    @staticmethod
    def twice(x: Int) -> Int:
        return 2 * x


def width() -> String:
    comptime if size_of[Int]() == 8:
        return "64-bit"
    else:
        return "not 64-bit"


def main():
    comptime packed_size = size_of[UInt8]() + size_of[UInt32]()
    comptime assert packed_size == 5, "packed size must be 5"
    print("size_of Padded (default layout)          =", size_of[Padded]())
    print("packed size (no @packed; sum of fields)  =", packed_size)
    print("@no_inline add(2, 3) =", add(2, 3))
    print("@always_inline sub(5, 3) =", sub(5, 3))
    print("@deprecated old_add(2, 3) =", old_add(2, 3))
    print("comptime if size_of[Int]() == 8 chose:", width())
    print("comptime assert packed_size == 5 passed at compile time")
    print("@staticmethod Util.twice(21) =", Util.twice(21))
