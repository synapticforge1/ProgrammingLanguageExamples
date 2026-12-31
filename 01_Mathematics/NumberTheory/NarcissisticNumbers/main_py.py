# Rosetta Code: Narcissistic decimal number - https://rosettacode.org/wiki/Narcissistic_decimal_number
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
class Narcissistics:
    def __init__(self, max_len):
        self.max_len = max_len
        self.power = [0] * 10
        self.dsum = [0] * (max_len + 1)
        self.count = [0] * 10
        self.len = 0
        self.ord0 = ord('0')
        self.results = [] # Array to accumulate found narcissistic numbers

    def check_perm(self):
        out = [0] * 10
        s = str(self.dsum[0])
        for d in s:
            c = ord(d) - self.ord0
            out[c] += 1
            if out[c] > self.count[c]:
                return
        if len(s) == self.len:
            # Accumulate valid narcissistic number instead of printing immediately.
            self.results.append(self.dsum[0])

    def narc2(self, pos, d):
        if not pos:
            self.check_perm()
            return

        while True:
            self.dsum[pos - 1] = self.dsum[pos] + self.power[d]
            self.count[d] += 1
            self.narc2(pos - 1, d)
            self.count[d] -= 1
            if d == 0:
                break
            d -= 1

    def show(self, n):
        self.len = n
        # Clear previous results for each call
        self.results.clear()
        for i in range(len(self.power)):
            self.power[i] = i ** n
        self.dsum[n] = 0
        self.narc2(n, 9)
        # Sort the resulting array before printing
        self.results.sort()
        # Loop over the same length 'n' numbers to print all found numbers on a single line separated by a space.
        output = f'length {n}: '
        for j in range(len(self.results)):
            output += str(self.results[j]) + " "
        print(output)

if __name__== '__main__':
    narc = Narcissistics(8)
    for i in range(1, narc.max_len + 1):
        narc.show(i)
