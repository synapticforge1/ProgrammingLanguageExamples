# Rosetta Code: Assertions - https://rosettacode.org/wiki/Assertions
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
const x = 42

# @assert macro checks the supplied conditional expression, with the expression
# returned in the failed-assertion message
@assert x == 42
println("Assertion passed: the value is 42")

# Julia also has type assertions of the form, x::Type which can be appended to
# variable for type-checking at any point
# x::String
# ERROR: LoadError: TypeError: in typeassert, expected String, got Int64
