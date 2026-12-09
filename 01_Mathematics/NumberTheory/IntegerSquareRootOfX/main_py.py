from decimal import Decimal

def isqrt(x):
    if x < 0:
        raise ValueError("Argument cannot be negative")
    q = 1
    while q <= x:
        q <<= 2
    z = x
    r = 0
    while q > 1:
        q >>= 2
        t = z - r - q
        r >>= 1
        if t >= 0:
            z = t
            r += q
    return r

if __name__ == "__main__":
    print("The integer square root of integers from 0 to 65 are:")
    for i in range(66):
        print(f"{isqrt(i)} ", end="")
    print()

    print("\nThe integer square roots of powers of 7 from 7^1 up to 7^73 are:")
    print("power                                    7 ^ power                                                 integer square root")
    print("----- --------------------------------------------------------------------------------- -----------------------------------------")
    pow7 = 7
    for i in range(1, 74, 2):
        print(f"{i:2d} {pow7:84d}   {isqrt(pow7):41d}")
        pow7 *= 49