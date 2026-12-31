# Rosetta Code: Calmo numbers - https://rosettacode.org/wiki/Calmo_numbers
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
comptime limit = 1000


def is_prime(n: Int) -> Bool:
    if n < 2:
        return False
    if n % 2 == 0:
        return n == 2
    if n % 3 == 0:
        return n == 3
    var d = 5
    while d * d <= n:
        if n % d == 0:
            return False
        d += 2
        if n % d == 0:
            return False
        d += 4
    return True


def eligible_divisors(n: Int) -> List[Int]:
    var divs: List[Int] = []
    if n < 1:
        return divs^
    var k = 2 if n % 2 != 0 else 1
    var i = k + 1
    while i * i <= n:
        if n % i == 0:
            divs.append(i)
            var j = n // i
            if j != i:
                divs.append(j)
        i += k
    if len(divs) > 1:
        sort(divs)
    return divs^


def main() raises:
    print("Calmo numbers under 1,000:")
    print("Number  Eligible divisors           Partial sums")
    print("------------------------------------------------")
    for i in range(2, limit):
        var ed = eligible_divisors(i)
        var edc = len(ed)
        if edc == 0 or edc % 3 != 0:
            continue
        var is_calmo = True
        var ps: List[Int] = []
        for j in range(0, edc, 3):
            var s = ed[j] + ed[j + 1] + ed[j + 2]
            if not is_prime(s):
                is_calmo = False
                break
            ps.append(s)
        if is_calmo:
            var num = String(i)
            var pad = String("")
            for _ in range(3 - num.byte_length()):
                pad += " "
            print(pad + num + "     [" + ", ".join(ed) + "]  \t[" + ", ".join(ps) + "]")
