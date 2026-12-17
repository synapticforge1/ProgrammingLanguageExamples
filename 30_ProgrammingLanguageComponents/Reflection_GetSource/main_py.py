# Rosetta Code: Reflection/Get source - https://rosettacode.org/wiki/Reflection/Get_source
# Based on the Rosetta Code Python solution (GFDL 1.3), adapted to also show a function of this program. See ATTRIBUTION.md.
# Python reflection: os.__file__ (the Rosetta Code code) and the inspect module give a module's file and a function's source.
import inspect
import os


def some_func():
    print("some_func called")


# The Rosetta Code solution: the file a module was loaded from (reduced to its base name).
print("Module os is defined in:", os.path.basename(os.__file__))

lines, first = inspect.getsourcelines(some_func)
print("Function :", some_func.__name__)
print("File     :", os.path.basename(inspect.getsourcefile(some_func)))
print("Line     :", first)
print("Source   :")
print("".join(lines), end="")
