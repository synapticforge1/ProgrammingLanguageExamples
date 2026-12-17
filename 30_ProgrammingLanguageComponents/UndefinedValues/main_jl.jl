# Rosetta Code: Undefined values - https://rosettacode.org/wiki/Undefined_values
# Based on the Rosetta Code Julia solution (GFDL 1.3) (`nothing` marks an undefined value), adapted to the shared test data. See ATTRIBUTION.md.
# Julia has no null; reading an unassigned global raises UndefVarError, and `nothing` is the explicit "no value".
name = nothing
check(which) = isnothing(name) && println("name is undefined at ", which, " check")

check("first")
global name = "Chocolate"
check("second")
global name = nothing
check("third")
global name = 42
check("fourth")
println("Done")
