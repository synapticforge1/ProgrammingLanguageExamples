# Rosetta Code: Chebyshev coefficients - https://rosettacode.org/wiki/Chebyshev_coefficients
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
# The last column checks |approx - func(x)| < 1e-12: the digits of the difference itself (up to 4.7e-13) depend on the rounding of the math library (D74).
using Printf

mutable struct Cheb
    c::Vector{Float64}
    min::Float64
    max::Float64
end

function Cheb(min::Float64, max::Float64, ncoeff::Int, nnodes::Int, fn::Function)::Cheb
    c = Cheb(Vector{Float64}(undef, ncoeff), min, max)
    f = Vector{Float64}(undef, nnodes)
    p = Vector{Float64}(undef, nnodes)
    z = (max + min) / 2
    r = (max - min) / 2
    for k in 0:nnodes-1
        p[k+1] = π * (k + 0.5) / nnodes
        f[k+1] = fn(z + cos(p[k+1]) * r)
    end
    n2 = 2 / nnodes
    for j in 0:nnodes-1
        s = sum(fk * cos(j * pk) for (fk, pk) in zip(f, p))
        c.c[j+1] = s * n2
    end
    return c
end

function evaluate(c::Cheb, x::Float64)::Float64
    x1 = (2x - c.max - c.min) / (c.max - c.min)
    x2 = 2x1
    t = s = 0
    for j in length(c.c):-1:2
        t, s = x2 * t - s + c.c[j], t
    end
    return x1 * t - s + c.c[1] / 2
end

fn = cos
c  = Cheb(0.0, 1.0, 10, 10, fn)
# values
println("Approximation:\n\t x \t func(x) \t approx \t |diff| < 1e-12")
const n = 20
for i in 0.0:n
    x = (c.min * (n - i) + c.max * i) / n
    computed = fn(x)
    approx   = evaluate(c, x)
    @printf("\t%.3f \t%.10f \t%.10f \t%s\n", x, computed, approx, abs(approx - computed) < 1e-12 ? "yes" : "no")
end
