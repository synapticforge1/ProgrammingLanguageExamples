# Rosetta Code: Send an unknown method call - https://rosettacode.org/wiki/Send_an_unknown_method_call
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
const functions = Dict{String,Function}(
    "foo" => x -> 42 + x,
    "bar" => x -> 42 * x)

name = "foo"
println(functions[name](5))
