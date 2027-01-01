# Rosetta Code: Narcissistic decimal number - https://rosettacode.org/wiki/Narcissistic_decimal_number
# Based on this collection's earlier Python versions (nn_py_Slow.py, nn_py_Medium.py and nn_py_Fast.py in ../SpeedTest_NarcissiticNumbers). See ATTRIBUTION.md.
# Three ways to find the numbers that equal the sum of their digits, each raised to the number of digits (153 = 1 + 125 + 27).
# The first two test every number. The third restructures the search: the order of the digits does not change the sum, so it
# tries each combination of digits once. The results go to stdout, the times to stderr.
import sys
import time


# Tests every number; takes the digits off with division and looks their powers up in a table.
def by_division(max_len):
    found = []
    for length in range(1, max_len + 1):
        power = [d ** length for d in range(10)]
        for n in range(0 if length == 1 else 10 ** (length - 1), 10 ** length):
            rest, total = n, 0
            while rest:
                rest, digit = divmod(rest, 10)
                total += power[digit]
            if total == n:
                found.append(n)
    return found


# Tests every number; reads the digits from its text and computes each power again.
def by_text(max_len):
    found = []
    for n in range(10 ** max_len):
        text = str(n)
        total = 0
        for c in text:
            total += int(c) ** len(text)
        if total == n:
            found.append(n)
    return found


# Tries each combination of digits once: a sum is narcissistic when its own digits are the combination that made it.
def by_combinations(max_len):
    found = []
    count = [0] * 10  # how often each digit is in the combination

    def check(total, length):
        text = str(total)
        if len(text) != length:
            return
        seen = [0] * 10
        for c in text:
            digit = ord(c) - 48
            seen[digit] += 1
            if seen[digit] > count[digit]:
                return
        found.append(total)

    # Adds `places` more digits, none larger than `digit`.
    def extend(places, digit, total, length, power):
        if places == 0:
            check(total, length)
            return
        for d in range(digit, -1, -1):
            count[d] += 1
            extend(places - 1, d, total + power[d], length, power)
            count[d] -= 1

    for length in range(1, max_len + 1):
        extend(length, 9, 0, length, [d ** length for d in range(10)])
    return sorted(found)


def report(name, search, max_len):
    start = time.perf_counter()
    found = search(max_len)
    ms = (time.perf_counter() - start) * 1000
    print(f"{name}, up to {max_len} digits: {len(found)} found")
    print(" ".join(map(str, found)))
    print(f"{name}, up to {max_len} digits: {ms:.3f} ms", file=sys.stderr)


if __name__ == "__main__":
    report("Every number, by division", by_division, 6)
    report("Every number, by text", by_text, 6)
    report("Each combination of digits", by_combinations, 6)
    report("Each combination of digits", by_combinations, 15)
