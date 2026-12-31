# Rosetta Code: Verify distribution uniformity/Naive - https://rosettacode.org/wiki/Verify_distribution_uniformity/Naive
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Shared data (D29): the five-sided dice come from the minstd generator (state starts at 1, state = state * 48271 mod 2147483647, face = 1 + the whole part of state * 5 / 2147483647), one state for both runs.


comptime m = 2147483647


struct Minstd:
    var state: Int

    def __init__(out self):
        self.state = 1


def dice5(mut r: Minstd) -> Int:
    r.state = r.state * 48271 % m
    return 1 + r.state * 5 // m


def padded(n: Int) -> String:
    var s = String(n)
    return " " * (5 - s.byte_length()) + s if s.byte_length() < 5 else s


def check_dist(gen: def(mut Minstd) thin -> Int, mut r: Minstd, n_repeats: Int, tolerance: Float64 = 0.5) raises:
    var occurs = Dict[Int, Int]()
    for _ in range(n_repeats):
        var d = gen(r)
        occurs[d] = occurs.get(d, 0) + 1

    var expected = n_repeats // len(occurs)
    var max_error = Int(Float64(expected) * tolerance / 100.0)
    print("Repetitions = ", n_repeats, ", Expected = ", expected, sep="")
    print("Tolerance = ", tolerance, "%, Max Error = ", max_error, "\n", sep="")
    print("Integer   Occurrences   Error  Acceptable")
    var all_acceptable = True
    var faces = List[Int]()
    for k in occurs.keys():
        faces.append(k)
    sort(faces)
    for k in faces:
        var v = occurs[k]
        var error = abs(v - expected)
        var acceptable = "Yes" if error <= max_error else "No"
        if error > max_error:
            all_acceptable = False
        print("  ", k, "        ", padded(v), "      ", padded(error), "     ", acceptable, sep="")

    print("\nAcceptable overall:", "Yes" if all_acceptable else "No")


def main() raises:
    var r = Minstd()
    check_dist(dice5, r, 1_000_000)
    print()
    check_dist(dice5, r, 100_000)
