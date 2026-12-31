# Rosetta Code: Detect division by zero - https://rosettacode.org/wiki/Detect_division_by_zero
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared output. See ATTRIBUTION.md.
isdefinite(n::Number) = !isnan(n) && !isinf(n)

function div_check(x, y)
    d = x / y
    isdefinite(d) ? string(d) : "Attempt to divide by zero"
end

println(div_check(0, 40))
println(div_check(40, 0))
