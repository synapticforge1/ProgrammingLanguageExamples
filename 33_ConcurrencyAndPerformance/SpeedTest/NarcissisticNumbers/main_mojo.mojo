# Rosetta Code: Narcissistic decimal number - https://rosettacode.org/wiki/Narcissistic_decimal_number
# Transliterated from main_py.py. Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Three ways to find the numbers that equal the sum of their digits, each raised to the number of digits (153 = 1 + 125 + 27).
# The first two test every number. The third restructures the search: the order of the digits does not change the sum, so it
# tries each combination of digits once. The results go to stdout, the times to stderr.
from std.sys import stderr
from std.time import perf_counter_ns


def digit_powers(exponent: Int) -> Array[Int, 10]:
    var power = Array[Int, 10](fill=0)
    for d in range(10):
        power[d] = d**exponent
    return power^


def by_division(max_len: Int) -> List[Int]:
    """Tests every number; takes the digits off with division and looks their powers up in a table."""
    var found = List[Int]()
    for length in range(1, max_len + 1):
        var power = digit_powers(length)
        for n in range(0 if length == 1 else 10 ** (length - 1), 10**length):
            var rest = n
            var total = 0
            while rest > 0:
                total += power[rest % 10]
                rest //= 10
            if total == n:
                found.append(n)
    return found^


def by_text(max_len: Int) -> List[Int]:
    """Tests every number; reads the digits from its text and computes each power again."""
    var found = List[Int]()
    for n in range(10**max_len):
        var text = String(n)
        var total = 0
        for c in text.as_bytes():
            total += (Int(c) - 48) ** text.byte_length()
        if total == n:
            found.append(n)
    return found^


struct Combinations:
    """Tries each combination of digits once.

    A sum is narcissistic when its own digits are the combination that made it. Unlike Python, a step chooses how often
    one digit occurs, and the ten digit counts are packed into one UInt64, 4 bits each. A table gives the packed counts
    of three digits at once, so the check is a few additions and one comparison.
    """

    comptime width = 15  # every sum is read as 15 digits, with zeros in front
    var counts_of: Array[UInt64, 1000]  # the packed digit counts of 000 to 999
    var power: Array[Int, 10]
    var length: Int
    var found: List[Int]

    def __init__(out self):
        self.counts_of = Array[UInt64, 1000](fill=0)
        for i in range(1000):
            self.counts_of[i] = one(i % 10) + one(i // 10 % 10) + one(i // 100)
        self.power = digit_powers(1)
        self.length = 1
        self.found = List[Int]()

    def search(mut self, max_len: Int):
        for length in range(1, max_len + 1):
            self.length = length
            self.power = digit_powers(length)
            self.extend(length, 9, 0, UInt64(self.width - length))
        sort(self.found)

    def extend(mut self, places: Int, digit: Int, start_total: Int, start_counts: UInt64):
        """Fills `places` more places with the digits from `digit` down to 0."""
        var total = start_total
        var counts = start_counts
        for left in range(places, -1, -1):
            if digit == 1:
                # After the ones, the places that are left hold zeros, which add nothing to the sum.
                self.check(total, counts + UInt64(left))
            else:
                self.extend(left, digit - 1, total, counts)
            total += self.power[digit]
            counts += one(digit)

    def check(mut self, total: Int, counts: UInt64):
        # Note (Mojo 1.2): % and // on a signed Int round down for negative numbers, which takes extra steps. With UInt the
        # search takes 7 ms, not 15.5.
        var low = UInt(total) % 1_000_000_000
        var high = UInt(total) // 1_000_000_000
        var own = (
            self.counts_of[low % 1000]
            + self.counts_of[low // 1000 % 1000]
            + self.counts_of[low // 1_000_000]
            + self.counts_of[high % 1000]
            + self.counts_of[high // 1000 % 1000]
        )
        # The counts include the zeros in front, so the length is tested too.
        if own == counts and String(total).byte_length() == self.length:
            self.found.append(total)


def one(digit: Int) -> UInt64:
    return UInt64(1) << UInt64(4 * digit)


def by_combinations(max_len: Int) -> List[Int]:
    var combinations = Combinations()
    combinations.search(max_len)
    return combinations.found.copy()


def report(name: String, search: def(Int) thin -> List[Int], max_len: Int):
    var start = perf_counter_ns()
    var found = search(max_len)
    var us = Int(perf_counter_ns() - start) // 1000
    print(name, ", up to ", max_len, " digits: ", len(found), " found", sep="")
    print(" ".join(found))
    # format() takes no precision, so the three decimals are written by hand.
    var decimals = String(us % 1000 + 1000)[byte=1:]
    print(name, ", up to ", max_len, " digits: ", us // 1000, ".", decimals, " ms", sep="", file=stderr)


def main():
    report("Every number, by division", by_division, 6)
    report("Every number, by text", by_text, 6)
    report("Each combination of digits", by_combinations, 6)
    report("Each combination of digits", by_combinations, 15)
