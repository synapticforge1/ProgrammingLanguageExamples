# Rosetta Code: Combinations and permutations - https://rosettacode.org/wiki/Combinations_and_permutations
# Transliterated from main_py.py (the Rosetta Code Julia solution needs the SpecialFunctions package, which is not part of the standard library). Task text: GFDL 1.3. See ATTRIBUTION.md.
function perm(n::Float64, k::Float64)
    result = 1.0
    i = 0.0
    while i < k
        result *= n - i
        i += 1.0
    end
    return result
end

comb(n::Float64, k::Float64) = perm(n, k) / perm(k, k)

const P = 12.0
const C = 60.0
j = 1.0
k = 10.0
while j < P
    println("P($P,$j) = $(Int64(floor(perm(P, j))))")
    global j += 1.0
end
while k < C
    println("C($C,$k) = $(Int64(floor(comb(C, k))))")
    global k += 10.0
end
