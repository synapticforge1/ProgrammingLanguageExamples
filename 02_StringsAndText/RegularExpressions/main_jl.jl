# Rosetta Code: Regular expressions - https://rosettacode.org/wiki/Regular_expressions
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
s = "This is a string"
if occursin(r"string$", s)
    println("Ends with string.")
end

s = replace(s, r" a " => " another ")
println(s)
