# Rosetta Code: Arithmetic derivative - https://rosettacode.org/wiki/Arithmetic_derivative
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
def prime_factors(n):
    if n < 2:
        return []
    factors = []
    inc = [4, 2, 4, 2, 4, 6, 2, 6]
    while n % 2 == 0:
        factors.append(2)
        n //= 2
    while n % 3 == 0:
        factors.append(3)
        n //= 3
    while n % 5 == 0:
        factors.append(5)
        n //= 5
    k, i = 7, 0
    while k * k <= n:
        if n % k == 0:
            factors.append(k)
            n //= k
        else:
            k += inc[i]
            i = (i + 1) % 8
    if n > 1:
        factors.append(n)
    return factors

def D(n):
    if n < 0:
        return -D(-n)
    if n < 2:
        return 0
    factors = []
    if n < 1e19:
        factors = prime_factors(int(n))
    else:
        g = int(n / 100)
        factors = prime_factors(g)
        factors.extend([2, 2, 5, 5])
    length = len(factors)
    if length == 1:
        return 1
    if length == 2:
        return float(factors[0] + factors[1])
    d = n / float(factors[0])
    return D(d) * float(factors[0]) + d

if __name__=='__main__':
    ad = [0] * 200
    for n in range(-99, 101):
        ad[n + 99] = int(D(float(n)))

    for n in range(200):
        print(f"{ad[n]:4}", end=" ")
        if (n + 1) % 10 == 0:
            print()

    print()
    pow = 1
    for m in range(1, 21):
        pow *= 10
        print(f"D(10^{m:2}) / 7 = {D(pow) / 7:.0f}")
