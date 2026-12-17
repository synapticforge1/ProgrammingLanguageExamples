# Rosetta Code: Call a function - https://rosettacode.org/wiki/Call_a_function
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Changed: round(2.5) became round(2.6) so every language prints 3 (Python rounds half to even, JavaScript half up).
import math

def fun1():
    print("No arguments")

def fun2(i):
    print(f"One argument = {i}")

def fun3(i, j=0):
    print(f"One required argument = {i}, one optional argument = {j}")

def fun4(*v):
    print(f"Variable number of arguments = {list(v)}")

def fun5(i):
    return i * i

def fun6(i, f):
    return f(i)

def fun7(i):
    return i / 2.0

def fun8(x):
    return lambda y: x + " " + y

if __name__ == "__main__":
    fun1()              # no arguments
    fun2(2)             # fixed number of arguments, one here
    fun3(3)             # optional argument, default value used here
    fun4(4, 5, 6)       # variable number of arguments
    fun3(j=8, i=7)      # using named arguments, order unimportant
    b = False
    if b:
        fun1()
    else:
        fun2(9)         # statement context
    print(1 + fun6(4, fun5) + 3)  # first class context within an expression
    print(fun5(5))      # obtaining return value
    print(round(2.6))   # no distinction between built-in and user-defined functions
    fun1()              # calling sub-routine which has a None return type by default
    print(fun7(11))     # calling function with a return type of float
    print(fun8("Hello")("world"))   # partial application isn't supported though you can do this

