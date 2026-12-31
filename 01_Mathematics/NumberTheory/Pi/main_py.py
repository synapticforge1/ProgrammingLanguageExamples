# Rosetta Code: Pi - https://rosettacode.org/wiki/Pi
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
class PiGenerator:
    def __init__(self):
        self.q = 1
        self.r = 0
        self.t = 1
        self.k = 1
        self.n = 3
        self.l = 3

    def __iter__(self):
        return self

    def __next__(self):
        while True:
            if 4 * self.q + self.r - self.t < self.n * self.t:
                result = self.n
                nr = 10 * (self.r - self.n * self.t)
                self.n = ((10 * (3 * self.q + self.r)) // self.t) - 10 * self.n
                self.q *= 10
                self.r = nr
                return result
            else:
                nr = (2 * self.q + self.r) * self.l
                nn = (self.q * (7 * self.k) + 2 + (self.r * self.l)) // (self.t * self.l)
                self.q *= self.k
                self.t *= self.l
                self.l += 2
                self.k += 1
                self.n = nn
                self.r = nr

def main():
    pi_generator = PiGenerator()
    i = 0
    count = 0
    for digit in pi_generator:
        print(digit, end="")
        i += 1
        count += 1
        if i == 40:
            print()
            i = 0
        if count == 1000:
            break

if __name__ == "__main__":
    main()

