# Rosetta Code: Infinity - https://rosettacode.org/wiki/Infinity
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
function show_inf(x)
    println(isinf(x))
    println(isfinite(x))
    println(x < 0, " ", x > 0)
end

show_inf(Inf)   # +∞ (Inf32 == Inf64 == Inf16 == Inf)
show_inf(-Inf)  # -∞
