# Rosetta Code: Narcissistic decimal number - https://rosettacode.org/wiki/Narcissistic_decimal_number
# Based on this collection's earlier Python versions (reference/nn_py_Slow.py, nn_py_Medium.py and nn_py_Fast.py). See ATTRIBUTION.md.
# Four ways to find the numbers that equal the sum of their digits, each raised to the number of digits (153 = 1 + 125 + 27).
# The first two test every number. The third restructures the search: the order of the digits does not change the sum, so it
# tries each combination of digits once. The fourth also drops the combinations that cannot fit any more, and finds all 89
# narcissistic numbers. 60 digits are enough: 61 nines give a sum of only 60 digits, so no longer number can be narcissistic.
# The results go to stdout, the times to stderr.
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


# Chooses how often each digit occurs, the nines first. The digits that are left can add between nothing and `places` times the
# next digit's power, so the sum lies between two limits. Where the limits start with the same digits, the sum starts with them
# too, and those digits must fit the combination. That drops nearly all of the combinations early.
def by_fitting(max_len):
    found = []
    count = [0] * 10

    # Fills `places` more places with the digits from `digit` down to 0. The first `fixed` digits of the sum are known; `seen`
    # says how often each digit is among them, and `small` how many of them are `digit` or less.
    def extend(digit, places, total, fixed, seen, small):
        low = str(total)
        high = str(total + places * power[digit])
        if len(low) > length or len(high) < length:
            return
        if len(high) == length:
            low = low.zfill(length)
            start = fixed
            while fixed < length and low[fixed] == high[fixed]:
                fixed += 1
            if fixed > start:
                seen = seen[:]
                for c in low[start:fixed]:
                    d = int(c)
                    seen[d] += 1
                    if d > digit:
                        if seen[d] > count[d]:
                            return
                    else:
                        small += 1
                        if small > places:
                            return
            if fixed == length:  # the limits are equal, and every digit fits
                found.append(total)
                return
        small -= seen[digit]
        for times in range(seen[digit], places - small + 1):
            count[digit] = times
            extend(digit - 1, places - times, total + times * power[digit], fixed, seen, small)

    for length in range(1, max_len + 1):
        power = [d ** length for d in range(10)]
        extend(9, length, 0, 0, [0] * 10, 0)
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
    report("Combinations that still fit", by_fitting, 15)
    report("Combinations that still fit", by_fitting, 60)
