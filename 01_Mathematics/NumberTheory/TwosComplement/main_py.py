# Rosetta Code: Two's complement - https://rosettacode.org/wiki/Two's_complement
# Based on the Rosetta Code Python solution (GFDL 1.3), adapted to the shared test data (32-bit patterns of ~n + 1 for seven values). See ATTRIBUTION.md.
MASK = 0xFFFFFFFF


def bits(n):
    # the 32-bit pattern of n (Python integers have no fixed width, so mask to 32 bits)
    return format(n & MASK, "032b")


for n in [0, 1, -1, 42, -42, 2147483647, -2147483648]:
    plus_one = ~n + 1  # the RC solution: -n is the same as ~n+1
    assert plus_one == -n
    # fold back into a signed 32-bit value (only -2147483648 changes: its two's complement is itself)
    result = ((plus_one + 2**31) & MASK) - 2**31
    print(f"n={n} bits={bits(n)} flipped={bits(~n)} plus_one={bits(plus_one)} result={result}")
