# Rosetta Code: Metaprogramming - https://rosettacode.org/wiki/Metaprogramming
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Mojo 1.2 has no syntax-tree API, no macros and no eval, so the Python ast rewrite (expand[1 + 2] becomes
# lambda x: x * (1 + 2) + 10) cannot be done on source text. The closest honest equivalent is Mojo's own
# metaprogramming: compile-time parameters and `comptime`. The expansion below is a function whose parameter A
# is fixed at compile time, so expand[3](5) is evaluated from x * 3 + 10 with A known to the compiler. The
# decorator part of the Python file becomes a parametric wrapper function (Mojo has no user-defined decorators).


def expand[a: Int](x: Int) -> Int:
    comptime addition = 10
    return x * a + addition


def traced[name: StaticString, f: def(Int, Int) thin -> Int](a: Int, b: Int) -> Int:
    var r = f(a, b)
    print(t"{name}({a}, {b}) -> {r}")
    return r


def add(a: Int, b: Int) -> Int:
    return a + b


def fib(n: Int) -> Int:
    if n < 2:
        return n
    return fib(n - 1) + fib(n - 2)


struct Pair[T: Copyable & Writable & Deinitable](Copyable):
    var first: Self.T
    var second: Self.T

    def __init__(out self, first: Self.T, second: Self.T):
        self.first = first.copy()
        self.second = second.copy()

    def show(self):
        print(t"Pair({self.first}, {self.second})")


def main() raises:
    # the expression 1 + 2 is evaluated at compile time and passed as a parameter
    comptime three = 1 + 2
    print(expand[three](5))

    # a decorator-like wrapper, chosen at compile time
    _ = traced["add", add](2, 3)

    # compile-time evaluation of an ordinary function
    comptime f20 = fib(20)
    print("fib(20) =", f20, "(computed at compile time)")

    # a loop unrolled by the compiler
    comptime for i in range(3):
        print("unrolled at compile time:", i)

    # a type generated from a parameter
    Pair[Int](1, 2).show()
    Pair[String]("a", "b").show()

    # compile-time assertion
    comptime assert f20 == 6765, "fib(20) must be 6765"
    print("static assert passed at compile time")
