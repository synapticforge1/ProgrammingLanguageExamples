# /// script
# dependencies = [
#     "gmpy2>=2.3.0",
# ]
# ///
# Rosetta Code: Pi - https://rosettacode.org/wiki/Pi
# Written for this collection. Task text: GFDL 1.3. See ATTRIBUTION.md.
# Calculates the first digits of pi in three ways. The first two bring out the digits one after another and need only ordinary
# whole numbers. The third adds up a fast series with very large whole numbers and gets all digits at the end.
# The results go to stdout, the times to stderr.
from sys import stderr
from time import perf_counter

import gmpy2
from gmpy2 import mpz

BILLION = 1_000_000_000


# The spigot of Stanley Rabinowitz and Stan Wagon. Pi is 2 + 1/3 * (2 + 2/5 * (2 + 3/7 * (2 + ...))): a number whose digits are all 2
# when place i is worth i / (2 * i + 1) of the place before it. Each pass multiplies it by 10, which brings out one digit of pi.
# A digit can still change because of a later one, so this makes 10 more digits than needed.
def one_digit_at_a_time(n):
    passes = n + 10
    places = passes * 10 // 3 + 10
    rest = [2] * places
    digits = []
    for _ in range(passes):
        carry = 0
        for i in range(places - 1, 0, -1):
            number = rest[i] * 10 + carry
            rest[i] = number % (2 * i + 1)
            carry = number // (2 * i + 1) * i
        number = rest[0] * 10 + carry
        digit = number // 10
        rest[0] = number % 10
        # A digit of 10 means that the one before it is 1 too low, and a 9 that gets 1 more becomes 0.
        if digit == 10:
            digit = 0
            i = len(digits) - 1
            while digits[i] == 9:
                digits[i] = 0
                i -= 1
            digits[i] += 1
        digits.append(digit)
    return "".join(map(str, digits[:n]))


# The same spigot, times 1,000,000,000 in each pass, which brings out nine digits. Nine digits need 30 places, so each pass can leave
# out the last 30 places of the one before. The last group is a spare one.
def nine_digits_at_a_time(n):
    passes = (n + 7) // 9 + 1
    rest = [2] * (passes * 30 + 10)
    groups = []
    for done in range(passes):
        carry = 0
        for i in range((passes - done) * 30 + 9, 0, -1):
            carry, rest[i] = divmod(rest[i] * BILLION + carry, 2 * i + 1)
            carry *= i
        if done == 0:
            carry += 2 * BILLION  # the first group is 3141592653
        elif carry >= BILLION:
            carry -= BILLION
            i = done - 1
            while groups[i] == BILLION - 1:
                groups[i] = 0
                i -= 1
            groups[i] += 1
        groups.append(carry)
    return "".join(f"{group:09}" for group in groups)[:n]


# Adds up the terms a..b-1 of the series of David and Gregory Chudnovsky, as one fraction t / q. p is what the terms after them have
# in common. Two halves are added as fractions, so that most of the work is a few multiplications of very large numbers.
def add_terms(a, b):
    if b - a <= 32:
        p = q = mpz(1)
        t = mpz(0)
        for k in range(a, b):
            if k > 0:
                p *= (6 * k - 5) * (2 * k - 1) * (6 * k - 1)
                factor = k * k * k * 10939058860032000
                q *= factor
                t *= factor
            term = p * (545140134 * k + 13591409)
            t = t - term if k % 2 else t + term
        return p, q, t
    middle = (a + b) // 2
    p1, q1, t1 = add_terms(a, middle)
    p2, q2, t2 = add_terms(middle, b)
    return p1 * p2, q1 * q2, t1 * q2 + p1 * t2


# Every term of the series gives 14 more digits. Pi is 426880 * sqrt(10005) / sum.
def all_at_once(n):
    _, q, t = add_terms(0, n // 14 + 2)
    root = gmpy2.isqrt(10005 * mpz(10) ** (2 * n + 10))  # has 6 digits more than needed
    return str(426880 * root * q // (t * 10**6))


def report(name, n, pi_digits):
    start = perf_counter()
    digits = pi_digits(n)
    ms = (perf_counter() - start) * 1000
    print(f"{name}, {n} digits: ends in {digits[-10:]}, sum of the digits = {sum(map(int, digits))}")
    print(f"{name}, {n} digits: {ms:.3f} ms", file=stderr)


report("One digit at a time", 1000, one_digit_at_a_time)
report("Nine digits at a time", 1000, nine_digits_at_a_time)
report("All at once", 1000, all_at_once)
report("All at once", 10000, all_at_once)
