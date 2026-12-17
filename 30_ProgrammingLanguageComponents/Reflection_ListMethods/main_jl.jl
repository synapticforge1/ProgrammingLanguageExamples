# Rosetta Code: Reflection/List methods - https://rosettacode.org/wiki/Reflection/List_methods
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
# Changed from the RC code: methods(println) lists dozens of Base methods with file paths and line numbers that change with
# the Julia version, so the example lists the methods of its own generic functions (signatures only, sorted).
area(x::Int) = x * x
area(x::Float64) = x * x
area(x::Int, y::Int) = x * y
area(x::String) = length(x)
describe(x) = "any"
describe(x::Number) = "number"

for f in (area, describe)
    ms = methods(f)
    println(length(ms), " methods for generic function \"", nameof(f), "\":")
    for s in sort!([string(m.sig) for m in ms])
        println("  ", s)
    end
end
