# Rosetta Code: Monte Carlo methods - https://rosettacode.org/wiki/Monte_Carlo_methods
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Changed (D29): random numbers come from the shared minstd generator (state starts at 1, state = state * 48271 mod 2147483647), one state for all three runs, instead of random.random.
# Changed (D29): a coordinate is the integer u = 2 * state - 2147483647 (x = u / 2147483647, between -1 and 1) and the test is u * u + v * v < 2147483647^2 instead of hypot(x, y) < 1, so no rounding decides a throw.
# Changed: the last run has 10,000,000 throws instead of 100,000,000, so that slower languages finish too; every estimate prints with 7 decimals, which is exact for these counts.
M = 2147483647
state = 1

def coordinate():
    global state
    state = state * 48271 % M
    return 2 * state - M

if __name__=="__main__":
    throws = 1000
    print("%.7f" % (4.0 * sum(sum([coordinate()**2
        for q in [0,1]]) < M * M
            for p in range(throws)) / float(throws)))

    throws = 1000000
    print("%.7f" % (4.0 * sum(sum([coordinate()**2
        for q in [0,1]]) < M * M
            for p in range(throws)) / float(throws)))

    throws = 10000000
    print("%.7f" % (4.0 * sum(sum([coordinate()**2
        for q in [0,1]]) < M * M
            for p in range(throws)) / float(throws)))
