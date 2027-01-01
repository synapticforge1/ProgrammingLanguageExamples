# Rosetta Code: Pi - https://rosettacode.org/wiki/Pi
# Transliterated from main_py.py. Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Calculates the first digits of pi in three ways. The first two bring out the digits one after another and need only ordinary
# whole numbers. The third adds up a fast series with very large whole numbers and gets all digits at the end.
# The results go to stdout, the times to stderr.
from std.ffi import OwnedDLHandle, c_int, c_size_t, c_ulong
from std.memory.alloc import unsafe_alloc
from std.os import getenv
from std.sys import stderr
from std.time import perf_counter_ns

comptime BILLION: UInt64 = 1_000_000_000


# The spigot of Stanley Rabinowitz and Stan Wagon. Pi is 2 + 1/3 * (2 + 2/5 * (2 + 3/7 * (2 + ...))): a number whose digits are
# all 2 when place i is worth i / (2 * i + 1) of the place before it. Each pass multiplies it by 10, which brings out one digit of
# pi. A digit can still change because of a later one, so this makes 10 more digits than needed.
def one_digit_at_a_time(n: Int) -> String:
    var passes = n + 10
    var places = passes * 10 // 3 + 10
    var rest = List[UInt32](length=places, fill=2)
    var digits = List[UInt8](capacity=passes)
    for done in range(passes):
        var carry: UInt32 = 0
        for i in range(places - 1, 0, -1):
            var odd = UInt32(2 * i + 1)
            var number = rest[i] * 10 + carry
            rest[i] = number % odd
            carry = number // odd * UInt32(i)
        var number = rest[0] * 10 + carry
        var digit = number // 10
        rest[0] = number % 10
        # A digit of 10 means that the one before it is 1 too low, and a 9 that gets 1 more becomes 0.
        if digit == 10:
            digit = 0
            var last = done - 1
            while digits[last] == 57:
                digits[last] = 48
                last -= 1
            digits[last] += 1
        digits.append(UInt8(48 + digit))
    return String(unsafe_from_utf8=Span(digits)[:n])


# The same spigot, times 1,000,000,000 in each pass, which brings out nine digits. Nine digits need 30 places, so each pass can
# leave out the last 30 places of the one before. The last group is a spare one.
def nine_digits_at_a_time(n: Int) -> String:
    var passes = (n + 7) // 9 + 1
    var rest = List[UInt32](length=passes * 30 + 10, fill=2)
    var groups = List[UInt64](capacity=passes)
    for done in range(passes):
        var carry: UInt64 = 0
        for i in range((passes - done) * 30 + 9, 0, -1):
            var odd = UInt64(2 * i + 1)
            var number = UInt64(rest[i]) * BILLION + carry
            var whole = number // odd
            rest[i] = UInt32(number - whole * odd)
            carry = whole * UInt64(i)
        if done == 0:
            carry += 2 * BILLION  # the first group is 3141592653
        elif carry >= BILLION:
            carry -= BILLION
            var last = done - 1
            while groups[last] == BILLION - 1:
                groups[last] = 0
                last -= 1
            groups[last] += 1
        groups.append(carry)
    var digits = String()
    for group in groups:
        digits += String(group).ascii_rjust(9, "0")
    return String(digits[byte=:n])


# A number of GMP, a library for large whole numbers.
struct Mpz:
    var allocated: c_int
    var size: c_int
    var limbs: UInt


comptime Number = Pointer[Mpz, MutUntrackedOrigin]
comptime One = def(Number) thin abi("C") -> None
comptime Two = def(Number, Number) thin abi("C") -> None
comptime Three = def(Number, Number, Number) thin abi("C") -> None
comptime Text = Pointer[UInt8, MutUntrackedOrigin]


# The functions of GMP that this program uses. Mojo finds them while the program runs. verify says where the library is; without it
# the system looks for it itself.
struct Gmp:
    var library: OwnedDLHandle
    var init: One
    var clear: One
    var import_words: def(Number, c_size_t, c_int, c_size_t, c_int, c_size_t, Pointer[UInt64, MutUntrackedOrigin]) thin abi("C") -> None
    var mul: Three
    var addmul: Three
    var submul: Three
    var tdiv_q: Three
    var sqrt: Two
    var ui_pow_ui: def(Number, c_ulong, c_ulong) thin abi("C") -> None
    var get_str: def(Text, c_int, Number) thin abi("C") -> Text
    var word: Pointer[UInt64, MutUntrackedOrigin]

    def __init__(out self) raises:
        self.library = OwnedDLHandle(getenv("EXAMPLE_LIBRARY", "libgmp.so.10"))
        var gmp = self.library.borrow()
        self.init = gmp.get_function[type_of(self.init)]("__gmpz_init")
        self.clear = gmp.get_function[type_of(self.clear)]("__gmpz_clear")
        self.import_words = gmp.get_function[type_of(self.import_words)]("__gmpz_import")
        self.mul = gmp.get_function[type_of(self.mul)]("__gmpz_mul")
        self.addmul = gmp.get_function[type_of(self.addmul)]("__gmpz_addmul")
        self.submul = gmp.get_function[type_of(self.submul)]("__gmpz_submul")
        self.tdiv_q = gmp.get_function[type_of(self.tdiv_q)]("__gmpz_tdiv_q")
        self.sqrt = gmp.get_function[type_of(self.sqrt)]("__gmpz_sqrt")
        self.ui_pow_ui = gmp.get_function[type_of(self.ui_pow_ui)]("__gmpz_ui_pow_ui")
        self.get_str = gmp.get_function[type_of(self.get_str)]("__gmpz_get_str")
        self.word = unsafe_alloc[UInt64](1)

    # mpz_set_ui takes only 32 bits on Windows; this takes 64 everywhere.
    def set(self, number: Number, value: Int):
        self.word[] = UInt64(value)
        self.import_words(number, 1, -1, 8, 0, 0, self.word)

    def big(self, value: Int) -> Number:
        var number = unsafe_alloc[Mpz](1)
        self.init(number)
        self.set(number, value)
        return number

    def free(self, *numbers: Number):
        for number in numbers:
            self.clear(number)
            number.unsafe_free()


# Adds up the terms a..b-1 of the series of David and Gregory Chudnovsky, as one fraction t / q. p is what the terms after them
# have in common. Two halves are added as fractions, so that most of the work is a few multiplications of very large numbers.
def add_terms(gmp: Gmp, a: Int, b: Int) -> Tuple[Number, Number, Number]:
    if b - a <= 32:
        var p = gmp.big(1)
        var q = gmp.big(1)
        var t = gmp.big(0)
        var factor = gmp.big(0)
        for k in range(a, b):
            if k > 0:
                gmp.set(factor, (6 * k - 5) * (2 * k - 1) * (6 * k - 1))
                gmp.mul(p, p, factor)
                gmp.set(factor, k * k * k)
                gmp.mul(q, q, factor)
                gmp.mul(t, t, factor)
                gmp.set(factor, 10939058860032000)
                gmp.mul(q, q, factor)
                gmp.mul(t, t, factor)
            gmp.set(factor, 545140134 * k + 13591409)
            if k % 2 == 1:
                gmp.submul(t, p, factor)
            else:
                gmp.addmul(t, p, factor)
        gmp.free(factor)
        return p, q, t
    var middle = (a + b) // 2
    var p, q, t = add_terms(gmp, a, middle)
    var p2, q2, t2 = add_terms(gmp, middle, b)
    gmp.mul(t, t, q2)
    gmp.addmul(t, p, t2)
    gmp.mul(p, p, p2)
    gmp.mul(q, q, q2)
    gmp.free(p2, q2, t2)
    return p, q, t


# Every term of the series gives 14 more digits. Pi is 426880 * sqrt(10005) / sum.
def all_at_once(n: Int) raises -> String:
    var gmp = Gmp()
    var p, q, t = add_terms(gmp, 0, n // 14 + 2)
    var root = gmp.big(0)
    var factor = gmp.big(10005)
    gmp.ui_pow_ui(root, 10, c_ulong(2 * n + 10))
    gmp.mul(root, root, factor)
    gmp.sqrt(root, root)  # has 6 digits more than needed
    gmp.mul(q, q, root)
    gmp.set(factor, 426880)
    gmp.mul(q, q, factor)
    gmp.set(factor, 1_000_000)
    gmp.mul(t, t, factor)
    gmp.tdiv_q(q, q, t)
    var text = unsafe_alloc[UInt8](n + 2)
    _ = gmp.get_str(text, 10, q)
    var digits = String(unsafe_from_utf8=Span(unsafe_ptr=text, length=n))
    text.unsafe_free()
    gmp.free(p, q, t, root, factor)
    gmp.word.unsafe_free()
    return digits


# format() takes no precision, so the decimals are written by hand.
def decimals(x: Float64, digits: Int) -> String:
    var scale = 10**digits
    var scaled = Int(x * Float64(scale) + 0.5)
    return String(scaled // scale) + "." + String(scaled % scale + scale)[byte=1:]


def report(name: String, n: Int, pi_digits: def(Int) thin raises -> String) raises:
    var start = perf_counter_ns()
    var digits = pi_digits(n)
    var ms = Float64(perf_counter_ns() - start) / 1e6
    var total = 0
    for digit in digits.as_bytes():
        total += Int(digit) - 48
    var title = String(name, ", ", n, " digits: ")
    print(title, "ends in ", digits[byte=n - 10:], ", sum of the digits = ", total, sep="")
    print(title, decimals(ms, 3), " ms", sep="", file=stderr)


def main() raises:
    report("One digit at a time", 1000, one_digit_at_a_time)
    report("Nine digits at a time", 1000, nine_digits_at_a_time)
    report("All at once", 1000, all_at_once)
    report("All at once", 10000, all_at_once)
