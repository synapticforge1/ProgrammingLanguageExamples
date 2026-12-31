# Rosetta Code: Calmo numbers - https://rosettacode.org/wiki/Calmo_numbers
# Adapted from the Rosetta Code Julia solution (GFDL 1.3), updated because the Primes package is not in the standard library (divisors and isprime are written out). See ATTRIBUTION.md.
function isprime(n::Integer)::Bool
    n < 2 && return false
    n % 2 == 0 && return n == 2
    d = 3
    while d * d <= n
        n % d == 0 && return false
        d += 2
    end
    return true
end

function divisors(n::Integer)::Vector{Int}
    divs = Int[]
    for i in 1:isqrt(n)
        if n % i == 0
            push!(divs, i)
            n ÷ i != i && push!(divs, n ÷ i)
        end
    end
    sort(divs)
end

function calmo_sums(n)
    divi = divisors(n)[begin+1:end-1]
    ndiv = length(divi)
    if ndiv > 0 && ndiv % 3 == 0
        sums = vec(sum(reshape(divi, (3, :)), dims = 1))
        all(isprime, sums) && return divi, sums
    end
    return nothing
end

println("Calmo numbers under 1,000:")
println("Number  Eligible divisors           Partial sums")
println("------------------------------------------------")
for n in 2:999
    r = calmo_sums(n)
    r === nothing && continue
    divi, sums = r
    println(lpad(n, 3), "     [", join(divi, ", "), "]  \t[", join(sums, ", "), "]")
end
