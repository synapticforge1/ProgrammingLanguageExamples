# Rosetta Code: Arithmetic derivative - https://rosettacode.org/wiki/Arithmetic_derivative
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data and output format; the Primes package (isprime, eachfactor) is not in the standard library, so factor_pairs below does the trial division. See ATTRIBUTION.md.

# the prime factorization of n as (prime, exponent) pairs, like Primes.eachfactor
function factor_pairs(n)
    pairs = Tuple{typeof(n),Int}[]
    p = oftype(n, 2)
    while p * p <= n
        if n % p == 0
            e = 0
            while n % p == 0
                n ÷= p
                e += 1
            end
            push!(pairs, (p, e))
        end
        p += p == 2 ? 1 : 2
    end
    n > 1 && push!(pairs, (n, 1))
    return pairs
end

D(n) = n < 0 ? -D(-n) : n < 2 ? zero(n) : (f = factor_pairs(n); length(f) == 1 && f[1][2] == 1) ? one(n) : typeof(n)(sum(e * n ÷ p for (p, e) in factor_pairs(n)))

foreach(p -> print(lpad(p[2], 4), " ", p[1] % 10 == 0 ? "\n" : ""), pairs(map(D, -99:100)))

println()
for m in 1:20
    println("D(10^", lpad(m, 2), ") / 7 = ", D(Int128(10)^m) ÷ 7)
end
