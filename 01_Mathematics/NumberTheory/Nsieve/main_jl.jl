# Original benchmark from this collection (not a Rosetta Code task): Nsieve
# Transliterated from main_py.py (not a Rosetta Code task). See ATTRIBUTION.md.
using Printf

function nsieve(n)
    count = 0
    flags = fill(false, n)
    for i in 2:n-1
        if !flags[i]
            count += 1
            for j in (i << 1):i:n-1
                flags[j] = true
            end
        end
    end
    @printf("Primes up to %8d %8d\n", n, count)
end

n = length(ARGS) > 0 ? parse(Int, ARGS[1]) : 4
for i in 0:2
    nsieve(10000 << (n - i))
end
