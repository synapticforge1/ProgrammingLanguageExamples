# Rosetta Code: Narcissistic decimal number - https://rosettacode.org/wiki/Narcissistic_decimal_number
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script


struct Narcissistics(Copyable, Movable):
    var max_len: Int
    var power: List[Int]
    var dsum: List[Int]
    var count: List[Int]
    var length: Int
    var results: List[Int]

    def __init__(out self, max_len: Int):
        self.max_len = max_len
        self.power = List[Int](length=10, fill=0)
        self.dsum = List[Int](length=max_len + 1, fill=0)
        self.count = List[Int](length=10, fill=0)
        self.length = 0
        self.results = List[Int]()

    def check_perm(mut self):
        var out = List[Int](length=10, fill=0)
        var s = String(self.dsum[0])
        for b in s.as_bytes():
            var c = Int(b) - 48
            out[c] += 1
            if out[c] > self.count[c]:
                return
        if s.byte_length() == self.length:
            self.results.append(self.dsum[0])

    def narc2(mut self, pos: Int, start: Int):
        if pos == 0:
            self.check_perm()
            return
        var d = start
        while True:
            self.dsum[pos - 1] = self.dsum[pos] + self.power[d]
            self.count[d] += 1
            self.narc2(pos - 1, d)
            self.count[d] -= 1
            if d == 0:
                break
            d -= 1

    def show(mut self, n: Int):
        self.length = n
        self.results.clear()
        for i in range(10):
            self.power[i] = i**n
        self.dsum[n] = 0
        self.narc2(n, 9)
        sort(self.results)
        var output = "length " + String(n) + ": "
        for r in self.results:
            output += String(r) + " "
        print(output)


def main():
    var narc = Narcissistics(8)
    for i in range(1, narc.max_len + 1):
        narc.show(i)
