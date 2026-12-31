# Rosetta Code: Nth root - https://rosettacode.org/wiki/Nth_root
# Adapted from the Rosetta Code Julia solution (GFDL 1.3), updated for Julia 1.x (DomainError needs a value). See ATTRIBUTION.md.
# A double holds about 17 significant digits; the digits printed after that are the exact value of that double, not of the root (as in main_py.py).
using Printf

function nthroot(n::Integer, r::Real)
    r < 0 || n == 0 && throw(DomainError(n))
    n < 0 && return 1 / nthroot(-n, r)
    r > 0 || return 0
    x = r / n
    prevdx = r
    while true
        y = x ^ (n - 1)
        dx = (r - y * x) / (n * y)
        abs(dx) ≥ abs(prevdx) && return x
        x += dx
        prevdx = dx
    end
end

rootname(n) = get(Dict(1 => "identity", 2 => "square root", 3 => "cube root"), n, "$(n)th root")

println("Nth Root:")
println("-" ^ 50)
for (precision, n, x) in [(10, 5, 34), (20, 10, 42), (30, 2, 5)]
    desc = "$(rootname(n)) of $x at precision $precision"
    @printf("%-40s -> %.*f\n", desc, precision, nthroot(n, x))
end
