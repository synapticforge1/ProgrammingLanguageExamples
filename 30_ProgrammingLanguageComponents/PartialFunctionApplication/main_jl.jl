# Rosetta Code: Partial function application - https://rosettacode.org/wiki/Partial_function_application
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
fs(f, s) = map(f, s)
f1(x) = 2x
f2(x) = x^2
fsf1(s) = fs(f1, s)
fsf2(s) = fs(f2, s)

s = [1, 2, 3, 4]
println(fsf1(s))
println(fsf2(s))
