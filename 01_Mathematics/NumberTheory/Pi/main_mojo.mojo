# Rosetta Code: Pi - https://rosettacode.org/wiki/Pi
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Mojo has no big integer type, so q, r and t are small digit-array integers: little-endian limbs in base 10^14, all of
# them 0..10^14-1 except the top one, which carries the sign (r is negative at times). k, l and n stay small Ints.

comptime base = 100_000_000_000_000


def linear(a: List[Int], ma: Int, b: List[Int], mb: Int, c: Int = 0) -> List[Int]:
    """Return a * ma + b * mb + c."""
    var n = max(len(a), len(b))
    var res = List[Int](capacity=n + 1)
    var carry = c
    for i in range(n):
        var v = carry
        if i < len(a):
            v += a[i] * ma
        if i < len(b):
            v += b[i] * mb
        carry = v // base  # // and % round down, so a negative v borrows
        res.append(v % base)
    res.append(carry)
    # drop zero limbs at the top, and fold a top limb of -1 into the one below
    while len(res) > 0 and (res[len(res) - 1] == 0 or (res[len(res) - 1] == -1 and len(res) > 1)):
        if res.pop() == -1:
            res[len(res) - 1] -= base
    return res^


def is_negative(a: List[Int]) -> Bool:
    return len(a) > 0 and a[len(a) - 1] < 0


def top(a: List[Int]) -> Float64:
    """The three top limbs as a float."""
    var x: Float64 = 0.0
    for j in range(1, 4):
        x = x * Float64(base) + (Float64(a[len(a) - j]) if len(a) >= j else 0.0)
    return x


def floor_div(a: List[Int], b: List[Int]) -> Int:
    """Return a // b for a small quotient: estimated from the top limbs, corrected with the exact remainder."""
    var ratio = top(a) / top(b)
    for _ in range(len(a), len(b)):
        ratio /= Float64(base)
    for _ in range(len(b), len(a)):
        ratio *= Float64(base)
    var quotient = Int(ratio)
    var rem = linear(a, 1, b, -quotient)
    while is_negative(rem):
        quotient -= 1
        rem = linear(rem, 1, b, 1)
    while True:
        var following = linear(rem, 1, b, -1)
        if is_negative(following):
            return quotient
        quotient += 1
        rem = following^


struct PiGenerator(Movable):
    var q: List[Int]
    var r: List[Int]
    var t: List[Int]
    var k: Int
    var n: Int
    var l: Int

    def __init__(out self):
        self.q = [1]
        self.r = List[Int]()
        self.t = [1]
        self.k = 1
        self.n = 3
        self.l = 3

    def next_digit(mut self) -> Int:
        while True:
            # 4 * q + r - t < n * t
            var upper = linear(self.q, 4, self.r, 1)
            if is_negative(linear(upper, 1, self.t, -(self.n + 1))):
                var result = self.n
                var nr = linear(self.r, 10, self.t, -10 * self.n)
                self.n = floor_div(linear(self.q, 30, self.r, 10), self.t) - 10 * self.n
                self.q = linear(self.q, 10, self.q, 0)
                self.r = nr^
                return result
            else:
                var nr = linear(self.q, 2 * self.l, self.r, self.l)
                var numerator = linear(self.q, 7 * self.k, self.r, self.l, 2)
                self.q = linear(self.q, self.k, self.q, 0)
                self.t = linear(self.t, self.l, self.t, 0)
                self.n = floor_div(numerator, self.t)
                self.l += 2
                self.k += 1
                self.r = nr^


def main():
    var pi_generator = PiGenerator()
    for count in range(1, 1001):
        print(pi_generator.next_digit(), end="")
        if count % 40 == 0:
            print()
