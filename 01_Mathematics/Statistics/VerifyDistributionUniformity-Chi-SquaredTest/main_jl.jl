# Rosetta Code: Verify distribution uniformity/Chi-squared test - https://rosettacode.org/wiki/Verify_distribution_uniformity/Chi-squared_test
# Adapted from the Rosetta Code Julia solution (GFDL 1.3), updated for the standard library alone (the solution uses the Distributions package). See ATTRIBUTION.md.
# The solution takes Chisq(2) for every data set; the degrees of freedom are the number of categories minus 1, so 4 here. ccdf_chisq is written out.
using Printf

# Lanczos approximation of log(gamma(x)) for x >= 0.5
function loggamma(x::Float64)::Float64
    p = [676.5203681218851, -1259.1392167224028, 771.32342877765313, -176.61502916214059,
         12.507343278686905, -0.13857109526572012, 9.9843695780195716e-6, 1.5056327351493116e-7]
    s = 0.99999999999980993 + sum(p[i] / (x + i - 1) for i in eachindex(p))
    t = x + 6.5
    return log(2π) / 2 + (x - 0.5) * log(t) - t + log(s)
end

# The chance that a chi-squared value with dof degrees of freedom is above chisqval:
# the upper incomplete gamma function of dof / 2 and chisqval / 2, divided by gamma(dof / 2)
function ccdf_chisq(dof::Int, chisqval::Float64)::Float64
    a, x = dof / 2, chisqval / 2
    x == 0 && return 1.0
    scale = exp(a * log(x) - x - loggamma(a))
    if x < a + 1 # 1 minus the lower function, from its power series
        term = total = 1 / a
        n = 1
        while abs(term) > 1e-17 * abs(total)
            term *= x / (a + n)
            total += term
            n += 1
        end
        return 1 - scale * total
    end
    # the continued fraction of the upper function, by Lentz's method
    b = x + 1 - a
    c = 1e300
    d = h = 1 / b
    for n in 1:1000
        an = -n * (n - a)
        b += 2
        d = 1 / (an * d + b)
        c = b + an / c
        h *= d * c
        abs(d * c - 1) < 1e-15 && break
    end
    return scale * h
end

function eqdist(data::Vector{T}, α::Float64=0.05)::Tuple{Float64,Float64,Bool} where T <: Real
    if ! (0 ≤ α ≤ 1); error("α must be in [0, 1]") end
    exp = sum(data) / length(data)
    chisqval = sum((x - exp) ^ 2 for x in data) / exp
    pval = ccdf_chisq(length(data) - 1, chisqval)
    return chisqval, pval, pval > α
end

data1 = [199809, 200665, 199607, 200270, 199649]
data2 = [522573, 244456, 139979,  71531,  21461]

for data in (data1, data2)
    chisqval, pval, uniform = eqdist(data)
    println("Data set: $data")
    @printf("dof: %d distance: %.4f\n", length(data) - 1, chisqval)
    @printf("probability: %.4f\n", pval)
    println("uniform?  ", uniform ? "Yes" : "No")
end
