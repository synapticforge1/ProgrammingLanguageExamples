# Rosetta Code: Executable library - https://rosettacode.org/wiki/Executable_library
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Single file (D42): this one file holds both parts of the task, the hailstone library functions with their own demo, and the client that uses them.
# D73: Mojo has no "run only if this is the main module" test, so the library demo is a function that the client calls first.


# ---- the library ----
def hailstone(start: Int) -> List[Int]:
    var n = start
    var seq: List[Int] = [n]
    while n > 1:
        if n & 1 == 1:
            n = 3 * n + 1
        else:
            n = n // 2
        seq.append(n)
    return seq^


# The library's own demo.
def library_main():
    var h = hailstone(27)
    var n = len(h)
    var head = List[Int](h[:4])
    var tail = List[Int](h[n - 4 :])
    print("hailstone(27) has", n, "elements, starts with", head, "and ends with", tail, end=".\n")
    var max_len = 0
    var max_n = 0
    for i in range(1, 100000):
        var length = len(hailstone(i))
        if length >= max_len:
            max_len = length
            max_n = i
    print("Maximum length ", max_len, " was found for hailstone(", max_n, ") for numbers <100,000", sep="")


# ---- the client ----
def main():
    library_main()

    var upto = 100000
    # Counter(...).most_common()[0]: the highest count, the first length seen on a tie
    var freq = Dict[Int, Int]()
    for n in range(1, upto):
        var length = len(hailstone(n))
        freq[length] = freq.get(length, 0) + 1
    var best_len = 0
    var best = 0
    for e in freq.items():
        if e.value > best:
            best = e.value
            best_len = e.key
    print("The length of hailstone sequence that is most common for")
    print("hailstone(n) where 1<=n<", upto, ", is ", best_len, ". It occurs ", best, " times.", sep="")
