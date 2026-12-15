# Rosetta Code: String comparison - https://rosettacode.org/wiki/String_comparison
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
show_value(v) = v isa AbstractString ? "'$v'" : "$v"

function compare(a, b)
    println()
    if a <  b println("$(show_value(a)) is strictly less than $(show_value(b))") end
    if a <= b println("$(show_value(a)) is less than or equal to $(show_value(b))") end
    if a >  b println("$(show_value(a)) is strictly greater than $(show_value(b))") end
    if a >= b println("$(show_value(a)) is greater than or equal to $(show_value(b))") end
    if a == b println("$(show_value(a)) is equal to $(show_value(b))") end
    if a != b println("$(show_value(a)) is not equal to $(show_value(b))") end
end

compare("YUP", "YUP")
compare("BALL", "BELL")
compare("24", "123")
compare(24, 123)
compare(5, 5)
