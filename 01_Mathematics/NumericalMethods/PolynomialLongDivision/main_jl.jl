# Rosetta Code: Polynomial long division - https://rosettacode.org/wiki/Polynomial_long_division
# Adapted from the Rosetta Code Julia solution (GFDL 1.3), updated for the standard library only (it called divrem of the Polynomials.jl package, written out here). See ATTRIBUTION.md.

# a polynomial is its coefficient vector, x^0 first, without zeros at the end
struct Poly
    coeffs::Vector{Float64}
    Poly(c) = new(c[1:something(findlast(!iszero, c), 0)])
end

degree(p::Poly) = length(p.coeffs) - 1

function Base.divrem(num::Poly, den::Poly)
    degree(den) < 0 && throw(DivideError())
    r = copy(num.coeffs)
    shifts = degree(num) - degree(den)
    q = zeros(max(shifts + 1, 0))
    for s in shifts:-1:0
        q[s + 1] = r[s + length(den.coeffs)] / den.coeffs[end]
        for (i, c) in enumerate(den.coeffs)
            r[s + i] -= q[s + 1] * c
        end
    end
    return Poly(q), Poly(r)
end

show_list(c) = "[" * join(c, ", ") * "]"

n = [-42, 0, -12, 1]
d = [-3, 1, 0, 0]
println("POLYNOMIAL LONG DIVISION")
println("  ", show_list(n), " / ", show_list(d), " =")
q, r = divrem(Poly(n), Poly(d))
println(" ", show_list(q.coeffs), " remainder ", show_list(r.coeffs))
