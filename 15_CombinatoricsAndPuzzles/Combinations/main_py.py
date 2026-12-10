# Rosetta Code: Combinations - https://rosettacode.org/wiki/Combinations
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
class Combinations:
    def __init__(self, m: int, n: int):
        self.m = m
        self.n = n
        self.combination = [0] * m
        self.generate(0)

    def generate(self, k: int):
        if k >= self.m:
            print(' '.join(map(str, self.combination)))
        else:
            for j in range(self.n):
                if k == 0 or j > self.combination[k - 1]:
                    self.combination[k] = j
                    self.generate(k + 1)

if __name__ == "__main__":
    Combinations(3, 5)
