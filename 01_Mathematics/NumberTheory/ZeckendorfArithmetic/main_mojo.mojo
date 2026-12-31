# Rosetta Code: Zeckendorf arithmetic - https://rosettacode.org/wiki/Zeckendorf_arithmetic
# Transliterated from main_go.go (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script


struct Zeckendorf(Copyable, Movable):
    var d_val: Int
    var d_len: Int

    def __init__(out self, x: String):
        self.d_val = 0
        self.d_len = (x.byte_length() - 1) // 2
        for ch in x.as_bytes():
            self.d_val = self.d_val * 2 + Int(ch) - 48

    def a(mut self, n: Int):
        var i = n
        while True:
            if self.d_len < i:
                self.d_len = i
            var j = (self.d_val >> (i * 2)) & 3
            if j < 2:
                return
            if j == 2:
                if (self.d_val >> ((i + 1) * 2)) & 1 == 1:
                    self.d_val += 1 << (i * 2 + 1)
                return
            self.d_val &= ~(3 << (i * 2))
            self.b((i + 1) * 2)
            i += 1

    def b(mut self, pos: Int):
        if pos == 0:
            self.inc()
            return
        if (self.d_val >> pos) & 1 == 0:
            self.d_val += 1 << pos
            self.a(pos // 2)
            if pos > 1:
                self.a(pos // 2 - 1)
        else:
            self.d_val &= ~(1 << pos)
            self.b(pos + 1)
            self.b(pos - (2 if pos > 1 else 1))

    def c(mut self, pos: Int):
        if (self.d_val >> pos) & 1 == 1:
            self.d_val &= ~(1 << pos)
            return
        self.c(pos + 1)
        if pos > 0:
            self.b(pos - 1)
        else:
            self.inc()

    def inc(mut self):
        self.d_val += 1
        self.a(0)

    def __iadd__(mut self, z2: Self):
        for gn in range((z2.d_len + 1) * 2):
            if (z2.d_val >> gn) & 1 == 1:
                self.b(gn)

    def __isub__(mut self, z2: Self):
        for gn in range((z2.d_len + 1) * 2):
            if (z2.d_val >> gn) & 1 == 1:
                self.c(gn)
        while self.d_len > 0 and (self.d_val >> (self.d_len * 2)) & 3 == 0:
            self.d_len -= 1

    def __imul__(mut self, z2: Self):
        var na = z2.copy()
        var nb = z2.copy()
        var nr = Zeckendorf("0")
        for i in range((self.d_len + 1) * 2 + 1):
            if (self.d_val >> i) & 1 > 0:
                nr += nb
            var nt = nb.copy()
            nb += na
            na = nt^
        self.d_val = nr.d_val
        self.d_len = nr.d_len

    def text(self) -> String:
        if self.d_val == 0:
            return "0"
        var dig: List[String] = ["00", "01", "10"]
        var dig1: List[String] = ["", "1", "10"]
        var s = dig1[(self.d_val >> (self.d_len * 2)) & 3]
        for i in range(self.d_len - 1, -1, -1):
            s += dig[(self.d_val >> (i * 2)) & 3]
        return s


def main():
    print("Addition:")
    var g = Zeckendorf("10")
    var xs: List[String] = ["10", "10", "1001", "1000", "10101"]
    for x in xs:
        g += Zeckendorf(x)
        print(g.text())

    print("\nSubtraction:")
    g = Zeckendorf("1000")
    g -= Zeckendorf("101")
    print(g.text())
    g = Zeckendorf("10101010")
    g -= Zeckendorf("1010101")
    print(g.text())

    print("\nMultiplication:")
    g = Zeckendorf("1001")
    g *= Zeckendorf("101")
    print(g.text())
    g = Zeckendorf("101010")
    g += Zeckendorf("101")
    print(g.text())
