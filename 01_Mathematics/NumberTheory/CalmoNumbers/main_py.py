# Rosetta Code: Calmo numbers - https://rosettacode.org/wiki/Calmo_numbers
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Changed: eligible_divisors had the odd/even step swapped (even n skipped the even divisors); output is unchanged.
import math

LIMIT = 1000

def is_prime(n):
    if n < 2:
        return False
    if n % 2 == 0:
        return n == 2
    if n % 3 == 0:
        return n == 3
    d = 5
    while d * d <= n:
        if n % d == 0:
            return False
        d += 2
        if n % d == 0:
            return False
        d += 4
    return True

def eligible_divisors(n):
    if n < 1:
        return []
    divs = []
    k = 2 if n % 2 else 1
    for i in range(k + 1, int(math.sqrt(n)) + 1, k):
        if n % i == 0:
            divs.append(i)
            j = n // i
            if j != i:
                divs.append(j)
    if len(divs) > 1:
        divs.sort()
    return divs

if __name__ == "__main__":  
    print("Calmo numbers under 1,000:")
    print("Number  Eligible divisors           Partial sums")
    print("------------------------------------------------")

    for i in range(2, LIMIT):
        ed = eligible_divisors(i)
        edc = len(ed)
        if edc == 0 or edc % 3 != 0:
            continue
        is_calmo = True
        ps = []
        for j in range(0, edc, 3):
            sum_of_divisors = ed[j] + ed[j+1] + ed[j+2]
            if not is_prime(sum_of_divisors):
                is_calmo = False
                break
            ps.append(sum_of_divisors)
        if is_calmo:
            print(f"{i:<3}     {ed}  \t{ps}")
