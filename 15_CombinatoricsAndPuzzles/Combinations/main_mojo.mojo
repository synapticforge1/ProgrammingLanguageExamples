# Rosetta Code: Combinations - https://rosettacode.org/wiki/Combinations
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script


struct Combinations:
    var m: Int
    var n: Int
    var combination: List[Int]

    def __init__(out self, m: Int, n: Int):
        self.m = m
        self.n = n
        self.combination = List[Int]()
        for _ in range(m):
            self.combination.append(0)
        self.generate(0)

    def generate(mut self, k: Int):
        if k >= self.m:
            var parts = List[String]()
            for c in self.combination:
                parts.append(String(c))
            print(" ".join(parts))
        else:
            for j in range(self.n):
                if k == 0 or j > self.combination[k - 1]:
                    self.combination[k] = j
                    self.generate(k + 1)


def main():
    _ = Combinations(3, 5)
