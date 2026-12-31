# Rosetta Code: Zeckendorf number representation - https://rosettacode.org/wiki/Zeckendorf_number_representation
# Adapted from the Rosetta Code Julia solution (GFDL 1.3), updated for Julia 1.x (pushfirst! instead of unshift!) and the shared test data. See ATTRIBUTION.md.
using Printf

function zeck(n)
    n <= 0 && return 0
    fib = [2,1]; while fib[1] < n pushfirst!(fib,sum(fib[1:2])) end
    dig = Int[]; for f in fib f <= n ? (push!(dig,1); n = n-f;) : push!(dig,0) end
    return dig[1] == 0 ? dig[2:end] : dig
end

# the distinct Fibonacci numbers from the first one >= n down to 1
function multipliers(n)
    fib = [2,1]; while fib[1] < n pushfirst!(fib,sum(fib[1:2])) end
    return fib
end

println("Fibonacci digit multipliers: ", multipliers(20))
for x = 0:20
    @printf("%3d: %8s\n", x, join(zeck(x)))
end
