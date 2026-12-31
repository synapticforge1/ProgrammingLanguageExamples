# Rosetta Code: Cumulative standard deviation - https://rosettacode.org/wiki/Cumulative_standard_deviation
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared output format. See ATTRIBUTION.md.
# A stateful function (a closure) that takes one number at a time.
using Printf

function makerunningstd(::Type{T} = Float64) where T
    ∑x = ∑x² = zero(T)
    n = 0
    function runningstd(x)
        ∑x  += x
        ∑x² += x ^ 2
        n   += 1
        s   = ∑x² / n - (∑x / n) ^ 2
        return s
    end
    return runningstd
end

# 14 significant digits (D74), plus ".0" on a whole number, like Python's repr
function fmt(x)
    s = @sprintf("%.14g", x)
    return occursin('.', s) || occursin('e', s) ? s : s * ".0"
end

test = Float64[2, 4, 4, 4, 5, 5, 7, 9]
rstd = makerunningstd()

for i in test
    println(Int(i), ", ", rstd(i) |> sqrt |> fmt)
end
