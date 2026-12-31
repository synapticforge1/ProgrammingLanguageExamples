# Rosetta Code: Pathological floating point problems - https://rosettacode.org/wiki/Pathological_floating_point_problems
# Transliterated from main_c.c (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# The bank uses decimal arithmetic rounded to 500 digits, half even, as Python's decimal context does (see main_py.py).

comptime e_str = "2.718281828459045235360287471352662497757247093699959574966967627724076630353547594571382178525166427427466391932003059921817413596629043572900334295260595630738132328627943490763233829880753195251019011573834187930702154089149934884167509244761460668082264800168477411853742345442437107539077744992069551702761838606261331384583000752044933826560297606737113200709328709127443747047230696977209310141692836819025515108657463772111252389784425056953696770785449969967946864454905987931636889230098793127736178215424999229576351"


# unsigned big integer: decimal digits, least significant first, no leading zeros (empty is zero)
struct Big(Copyable, Movable):
    var d: List[Int]

    def __init__(out self):
        self.d = List[Int]()

    @staticmethod
    def of(v0: Int) -> Big:
        var a = Big()
        var v = v0
        while v > 0:
            a.d.append(v % 10)
            v //= 10
        return a^

    @staticmethod
    def from_digits(var digits: List[Int]) -> Big:
        # digits are most significant first
        var a = Big()
        var i = len(digits) - 1
        while i >= 0:
            a.d.append(digits[i])
            i -= 1
        a.trim()
        return a^

    @staticmethod
    def pow10(s: Int) -> Big:
        var a = Big()
        for _ in range(s):
            a.d.append(0)
        a.d.append(1)
        return a^

    def trim(mut self):
        while len(self.d) > 0 and self.d[len(self.d) - 1] == 0:
            _ = self.d.pop()

    def size(self) -> Int:
        return len(self.d)

    def mul_small(mut self, k: Int):
        var carry = 0
        for i in range(len(self.d)):
            var v = self.d[i] * k + carry
            self.d[i] = v % 10
            carry = v // 10
        while carry > 0:
            self.d.append(carry % 10)
            carry //= 10

    def cmp(self, b: Big) -> Int:
        if len(self.d) != len(b.d):
            return -1 if len(self.d) < len(b.d) else 1
        var i = len(self.d) - 1
        while i >= 0:
            if self.d[i] != b.d[i]:
                return -1 if self.d[i] < b.d[i] else 1
            i -= 1
        return 0

    def add(mut self, b: Big):
        var n = max(len(self.d), len(b.d))
        var carry = 0
        for i in range(n):
            var x = self.d[i] if i < len(self.d) else 0
            var y = b.d[i] if i < len(b.d) else 0
            var v = x + y + carry
            if i < len(self.d):
                self.d[i] = v % 10
            else:
                self.d.append(v % 10)
            carry = v // 10
        if carry > 0:
            self.d.append(carry)

    # self -= b, requires self >= b
    def sub(mut self, b: Big):
        var borrow = 0
        for i in range(len(self.d)):
            var y = b.d[i] if i < len(b.d) else 0
            var v = self.d[i] - y - borrow
            borrow = 1 if v < 0 else 0
            self.d[i] = v + 10 if v < 0 else v
        self.trim()

    # drops the k lowest digits
    def shr(mut self, k: Int):
        var out = List[Int]()
        for i in range(k, len(self.d)):
            out.append(self.d[i])
        self.d = out^


# num / den with 16 decimals, half up (num, den > 0)
def div16(num: Big, den: Big) -> String:
    var r = num.copy()
    var q0 = 0
    while r.cmp(den) >= 0:
        r.sub(den)
        q0 += 1
    var f = List[Int]()
    for _ in range(17):
        r.mul_small(10)
        var dg = 0
        while r.cmp(den) >= 0:
            r.sub(den)
            dg += 1
        f.append(dg)
    if f[16] >= 5:
        var i = 15
        while i >= 0 and f[i] == 9:
            f[i] = 0
            i -= 1
        if i >= 0:
            f[i] += 1
        else:
            q0 += 1
    var out = String(q0) + "."
    for i in range(16):
        out += String(f[i])
    return out


def pad_left(s: String, n: Int) -> String:
    var out = s
    while out.byte_length() < n:
        out = " " + out
    return out


def pathological_series():
    # v(n) = M(n) / M(n-1) with M(k+1) = 111 M(k) - 1130 M(k-1) + 3000 M(k-2): the same sequence, in exact integers
    # (M(k) = -N(k) for k >= 2, where N(0) = 1, N(1) = 2, N(2) = -8; M(2), M(3), M(4) = 8, 148, 1388)
    var m = List[Big]()
    for _ in range(101):
        m.append(Big())
    m[2] = Big.of(8)
    m[3] = Big.of(148)
    m[4] = Big.of(1388)
    for k in range(4, 100):
        var t = m[k - 2].copy()
        t.mul_small(3000)
        var nxt = m[k].copy()
        nxt.mul_small(111)
        nxt.add(t)
        t = m[k - 1].copy()
        t.mul_small(1130)
        nxt.sub(t)
        m[k + 1] = nxt^
    var shown: List[Int] = [3, 4, 5, 6, 7, 8, 20, 30, 50, 100]
    for i in range(len(shown)):
        var n = shown[i]
        print(pad_left(String(n), 4), "->", div16(m[n], m[n - 1]))
    print()


# value = m / 10^s, rounded to 500 significant digits, half to even
def round500(mut m: Big, mut s: Int):
    if m.size() <= 500:
        return
    var k = m.size() - 500
    var c = 0
    if m.d[k - 1] != 5:
        c = 1 if m.d[k - 1] > 5 else -1
    else:
        for i in range(k - 1):
            if m.d[i] != 0:
                c = 1
    m.shr(k)
    s -= k
    if c > 0 or (c == 0 and m.d[0] % 2 == 1):
        m.add(Big.of(1))
        if m.size() > 500:
            m.shr(1)
            s -= 1


# the balance after the given years as 16-decimal text
def balance(years: Int) -> String:
    var digits = List[Int]()
    for b in e_str.as_bytes():
        if b != 46:
            digits.append(Int(b) - 48)
    var s = len(digits) - 1
    var neg = False
    var m = Big.from_digits(digits^)
    m.sub(Big.pow10(s))
    round500(m, s)
    for year in range(1, years + 1):
        m.mul_small(year)
        round500(m, s)
        var p = Big.pow10(s)
        if not neg:
            if m.cmp(p) >= 0:
                m.sub(p)
            else:
                p.sub(m)
                m = p^
                neg = True
        else:
            m.add(p)
        round500(m, s)
    # 16 decimals, half up: digits above s - 16, plus one when digit s - 17 is 5 or more
    var round_up = s - 17 < m.size() and m.d[s - 17] >= 5
    m.shr(s - 16)
    if round_up:
        m.add(Big.of(1))
    var out = String()
    if neg and m.size() > 0:
        out += "-"
    var total = max(m.size(), 17)
    var i = total - 1
    while i >= 0:
        out += String(m.d[i] if i < m.size() else 0)
        if i == 16:
            out += "."
        i -= 1
    return out


def chaotic_bank_society():
    print("Bank balance after 25 years = ", balance(25))
    print()
    for year in range(200, 256, 5):
        print(year, "->", balance(year))
    print()


def siegfried_rump():
    # 333.75 b^6 and 5.5 b^8 are integers because b is divisible by 4: 333.75 b^6 = 1335 (b/4) b^5, 5.5 b^8 = 11 (b/2) b^7
    # pos = 333.75 b^6 + 11 a^4 b^2 + 5.5 b^8, neg = a^2 (b^6 + 121 b^4 + 2); pos - neg = -2 here
    var a = 77617
    var b = 33096
    var pos = Big.of(1335 * (b // 4))
    for _ in range(5):
        pos.mul_small(b)
    var t = Big.of(11 * (b // 2))
    for _ in range(7):
        t.mul_small(b)
    pos.add(t)
    t = Big.of(11)
    for _ in range(4):
        t.mul_small(a)
    for _ in range(2):
        t.mul_small(b)
    pos.add(t)
    var neg = Big.of(1)  # b^6
    for _ in range(6):
        neg.mul_small(b)
    t = Big.of(121)
    for _ in range(4):
        t.mul_small(b)
    neg.add(t)
    neg.add(Big.of(2))
    neg.mul_small(a)
    neg.mul_small(a)
    # r = neg - pos, so the integer clauses sum to -r and f = -r + a / (2b) = (a - r 2b) / (2b)
    neg.sub(pos)
    neg.mul_small(2 * b)
    var av = Big.of(a)
    var den = Big.of(2 * b)
    if neg.cmp(av) >= 0:
        neg.sub(av)
        print("rump(77617, 33096) =  -" + div16(neg, den))
    else:
        av.sub(neg)
        print("rump(77617, 33096) =  " + div16(av, den))


def main():
    pathological_series()
    chaotic_bank_society()
    siegfried_rump()
