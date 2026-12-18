# Rosetta Code: Stack traces - https://rosettacode.org/wiki/Stack_traces
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Mojo 1.2 cannot walk the call stack at run time: std.reflection has source_location() (file, line, column of
# its own call site, known at compile time) but no traceback or frame API, and a crash prints no usable trace.
# So each function records its own source_location() in a List passed down the calls, and main prints that list
# innermost last, like Python's traceback.print_stack. The trace is built by hand, not discovered (D73).
from std.reflection import source_location


def base_name(path: String) -> String:
    var i = path.rfind("/")
    return String(path[byte = i + 1 : path.byte_length()])


def record(mut stack: List[String], name: String, file: String, line: Int):
    stack.append('  File "' + base_name(file) + '", line ' + String(line) + ", in " + name)


def g(mut stack: List[String]):
    var here = source_location()
    record(stack, "g", String(here.file_name()), here.line())


def f(mut stack: List[String]):
    var here = source_location()
    record(stack, "f", String(here.file_name()), here.line())
    g(stack)


def main():
    var stack: List[String] = []
    var here = source_location()
    record(stack, "<module>", String(here.file_name()), here.line())
    f(stack)
    for frame in stack:
        print(frame)
