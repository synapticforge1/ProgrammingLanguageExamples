# Rosetta Code: Call a function - https://rosettacode.org/wiki/Call_a_function
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Note: Mojo 1.2 has no closures that capture and return, so fun8 returns a small struct (Greeter) that remembers x and is called
# with () (partial application by hand). round(2.6) is used as in main_py.py.


def fun1():
    print("No arguments")


def fun2(i: Int):
    print("One argument =", i)


def fun3(i: Int, j: Int = 0):
    print("One required argument =", String(i) + ", one optional argument =", j)


def fun4(*v: Int):
    var xs = List[Int]()
    for e in v:
        xs.append(e)
    print("Variable number of arguments =", xs)


def fun5(i: Int) -> Int:
    return i * i


def fun6(i: Int, f: def(Int) thin -> Int) -> Int:
    return f(i)


def fun7(i: Int) -> Float64:
    return Float64(i) / 2.0


struct Greeter(Copyable, Movable):
    var x: String

    def __init__(out self, x: String):
        self.x = x

    def __call__(self, y: String) -> String:
        return self.x + " " + y


def fun8(x: String) -> Greeter:
    return Greeter(x)


def main() raises:
    fun1()  # no arguments
    fun2(2)  # fixed number of arguments, one here
    fun3(3)  # optional argument, default value used here
    fun4(4, 5, 6)  # variable number of arguments
    fun3(j=8, i=7)  # using named arguments, order unimportant
    var b = False
    if b:
        fun1()
    else:
        fun2(9)  # statement context
    print(1 + fun6(4, fun5) + 3)  # first class context within an expression
    print(fun5(5))  # obtaining return value
    print(Int(round(2.6)))  # no distinction between built-in and user-defined functions
    fun1()  # calling a function with no return value
    print(fun7(11))  # calling function with a return type of float
    print(fun8("Hello")("world"))  # partial application by hand
