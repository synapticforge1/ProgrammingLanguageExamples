# Rosetta Code: Function composition - https://rosettacode.org/wiki/Function_composition
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
compose(f::Function, g::Function) = (x) -> f(g(x))

fs = [compose(sin, asin), compose(cos, acos), compose(x -> x^3.0, x -> x^(1 / 3.0))]
println("[", join(map(f -> round(f(0.5), sigdigits = 14), fs), ", "), "]")
