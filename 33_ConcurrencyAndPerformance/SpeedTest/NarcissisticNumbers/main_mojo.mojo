# Rosetta Code: Narcissistic decimal number - https://rosettacode.org/wiki/Narcissistic_decimal_number
# Transliterated from main_py.py. Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Four ways to find the numbers that equal the sum of their digits, each raised to the number of digits (153 = 1 + 125 + 27).
# The first two test every number. The third restructures the search: the order of the digits does not change the sum, so it
# tries each combination of digits once. The fourth also drops the combinations that cannot fit any more, and finds all 89
# narcissistic numbers. 60 digits are enough: 61 nines give a sum of only 60 digits, so no longer number can be narcissistic.
# The results go to stdout, the times to stderr.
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


struct Fitting:
    """Chooses how often each digit occurs, the nines first. The digits that are left can add between nothing and `places` times the
    next digit's power, so the sum lies between two limits. Where the limits start with the same digits, the sum starts with them
    too, and those digits must fit the combination. That drops nearly all of the combinations early.

    A sum has up to 60 digits, too many for 64 bits, so it is kept in four parts of 15 digits, the highest part first.
    """

    comptime Sum = Array[UInt64, 4]
    comptime Counts = SIMD[DType.uint8, 16]
    comptime part_digits = 15
    comptime max_digits = 60
    comptime part_limit = UInt64(1_000_000_000_000_000)
    var unit: Array[UInt64, 15]  # what one of each digit in a part is worth: 10^14 to 1
    var power: Array[Self.Sum, 10]
    var count: Self.Counts
    var length: Int
    var found: List[String]  # with zeros in front, so that sorting texts sorts numbers

    def __init__(out self):
        self.unit = Array[UInt64, 15](fill=0)
        for i in range(15):
            self.unit[i] = UInt64(10 ** (14 - i))
        self.power = Array[Self.Sum, 10](fill=[0, 0, 0, 1])
        self.count = Self.Counts(0)
        self.length = 0
        self.found = List[String]()

    def search(mut self, max_len: Int):
        for length in range(1, max_len + 1):
            self.length = length
            for d in range(10):
                self.power[d] = Self.add(Self.Sum(fill=0), self.power[d], d)
            self.fill(9, length, Self.Sum(fill=0), 0, Self.Counts(0), 0)
        sort(self.found)

    @staticmethod
    def add(sum: Self.Sum, power: Self.Sum, times: Int) -> Self.Sum:
        """Returns sum + times * power."""
        var result = Self.Sum(fill=0)
        var carry = UInt64(0)
        for i in range(3, -1, -1):
            var value = sum[i] + power[i] * UInt64(times) + carry
            carry = value // Self.part_limit
            result[i] = value % Self.part_limit
        return result^

    def digit_at(self, sum: Self.Sum, place: Int) -> Int:
        return Int(sum[place // Self.part_digits] // self.unit[place % Self.part_digits] % 10)

    def fill(
        mut self, digit: Int, places: Int, total: Self.Sum, already_fixed: Int, already_seen: Self.Counts, already_small: Int
    ):
        """Fills `places` more places with the digits from `digit` down to 0. The first `fixed` digits of the sum are known; `seen`
        says how often each digit is among them, and `small` how many of them are `digit` or less.
        """
        var top = Self.add(total, self.power[digit], places)
        var first = Self.max_digits - self.length  # the place of the first digit; those before it must stay 0
        var fixed = already_fixed
        var seen = already_seen
        var small = already_small
        while fixed < Self.max_digits:
            var d = self.digit_at(total, fixed)
            if d != self.digit_at(top, fixed):
                break
            if fixed < first:
                if d != 0:
                    return
            else:
                if d == 0 and fixed == first and self.length > 1:
                    return
                seen[d] += 1
                if d > digit:
                    if seen[d] > self.count[d]:
                        return
                else:
                    small += 1
                    if small > places:
                        return
            fixed += 1
        if fixed == Self.max_digits:  # the limits are equal, and every digit fits
            var text = String()
            for i in range(Self.max_digits):
                text += String(self.digit_at(total, i))
            self.found.append(text)
            return
        var least = Int(seen[digit])
        small -= least
        for times in range(least, places - small + 1):
            self.count[digit] = UInt8(times)
            self.fill(digit - 1, places - times, Self.add(total, self.power[digit], times), fixed, seen, small)


def by_fitting(max_len: Int) -> List[String]:
    var fitting = Fitting()
    fitting.search(max_len)
    var texts = List[String]()
    for text in fitting.found:
        var start = 0
        while start < text.byte_length() - 1 and text.as_bytes()[start] == 48:
            start += 1
        texts.append(String(text[byte=start:]))
    return texts^


def texts_of[search: def(Int) thin -> List[Int]](max_len: Int) -> List[String]:
    var texts = List[String]()
    for n in search(max_len):
        texts.append(String(n))
    return texts^


def report(name: String, search: def(Int) thin -> List[String], max_len: Int):
    var start = perf_counter_ns()
    var found = search(max_len)
    var us = Int(perf_counter_ns() - start) // 1000
    print(name, ", up to ", max_len, " digits: ", len(found), " found", sep="")
    print(" ".join(found))
    # format() takes no precision, so the three decimals are written by hand.
    var decimals = String(us % 1000 + 1000)[byte=1:]
    print(name, ", up to ", max_len, " digits: ", us // 1000, ".", decimals, " ms", sep="", file=stderr)


def main():
    report("Every number, by division", texts_of[by_division], 6)
    report("Every number, by text", texts_of[by_text], 6)
    report("Each combination of digits", texts_of[by_combinations], 6)
    report("Each combination of digits", texts_of[by_combinations], 15)
    report("Combinations that still fit", by_fitting, 15)
    report("Combinations that still fit", by_fitting, 60)
