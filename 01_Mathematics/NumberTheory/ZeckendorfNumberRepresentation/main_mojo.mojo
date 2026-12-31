# Rosetta Code: Zeckendorf number representation - https://rosettacode.org/wiki/Zeckendorf_number_representation
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
from std.testing import assert_equal


struct Fib(Copyable, Movable):
    """The state of the Python generator: the next two members."""

    var memo: List[Int]

    def __init__(out self):
        self.memo = [1, 2]

    def next(mut self) -> Int:
        var total = 0
        for m in self.memo:
            total += m
        self.memo.append(total)
        return self.memo.pop(0)


def sequence_down_from_n(n: Int) -> List[Int]:
    var seq: List[Int] = []
    var fib = Fib()
    while True:
        var s = fib.next()
        seq.append(s)
        if s >= n:
            break
    seq.reverse()
    return seq^


def zeckendorf(n: Int) raises -> List[Int]:
    if n == 0:
        return [0]
    var seq = sequence_down_from_n(n)
    var digits: List[Int] = []
    var nleft = n
    for s in seq:
        if s <= nleft:
            digits.append(1)
            nleft -= s
        else:
            digits.append(0)
    assert_equal(nleft, 0, "Check all of n is accounted for")
    var total = 0
    for i in range(len(seq)):
        total += digits[i] * seq[i]
    assert_equal(total, n, "Assert digits are correct")
    while digits[0] == 0:
        # Remove any zeroes padding L.H.S.
        _ = digits.pop(0)
    return digits^


def pad(s: String, width: Int) -> String:
    return " " * (width - s.byte_length()) + s


def main() raises:
    var n = 20
    print("Fibonacci digit multipliers:", String(sequence_down_from_n(n)))
    for i in range(n + 1):
        print(pad(String(i), 3) + ":", pad("".join(zeckendorf(i)), 8))
