# Rosetta Code: Sparkline in unicode - https://rosettacode.org/wiki/Sparkline_in_unicode
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data and binning. See ATTRIBUTION.md.
using Printf

function sparklineit(arr)
    sparkchars = '\u2581':'\u2588'
    dyn = length(sparkchars)
    lo, hi = extrema(arr)
    b = @. min(floor(Int, dyn * (arr - lo) / (hi - lo)), dyn - 1) + 1
    return join(sparkchars[b])
end

lines = ["0 0 1 1", " 0 1 19 20", " 0 999 4000 4999 7000 7999",
         "1 2 3 4 5 6 7 8 7 6 5 4 3 2 1", "1.5, 0.5 3.5, 2.5 5.5, 4.5 7.5, 6.5 "]
for lin in lines
    v = split(strip(lin), r"\s+|\s*,\s*") .|> s -> parse(Float64, s)
    println("\nNumbers: ", lin)
    @printf("  min: %f; max: %f\n", minimum(v), maximum(v))
    println("  ", sparklineit(v))
end
