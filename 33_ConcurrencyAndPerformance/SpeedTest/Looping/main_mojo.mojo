# Original benchmark from this collection (not a Rosetta Code task): Looping
# Transliterated from main_py.py.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
from std.sys import stderr
from std.time import perf_counter_ns


def runner() -> String:
    var parts = List[String](capacity=1000000)
    for i in range(1, 1000001):
        parts.append(String(i))
    return " ".join(parts) + " "


def main():
    var start = perf_counter_ns()
    var output = runner()
    var end = perf_counter_ns()

    # The string itself is not printed (about 6.9 MB); a summary read back from it is.
    var count = 0
    for b in output.as_bytes():
        if b == 32:
            count += 1
    var pieces = output.split()
    print("Built a string of", count, "numbers:", output.byte_length(), "characters")
    print("Last number:", pieces[len(pieces) - 1])

    print(Float64(end - start) / 1e6, "milli-s", file=stderr)
