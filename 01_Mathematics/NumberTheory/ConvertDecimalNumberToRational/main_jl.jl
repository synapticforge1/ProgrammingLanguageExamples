# Rosetta Code: Convert decimal number to rational - https://rosettacode.org/wiki/Convert_decimal_number_to_rational
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
# The RC call is rationalize (default tolerance); the output is "n/d".
for d in (0.9054054, 0.518518, 0.75)
    r = rationalize(d)
    println(d, " ", numerator(r), "/", denominator(r))
end
for s in split("0.9054054 0.518518 0.75")
    r = rationalize(parse(Float64, s))
    println(s, " ", numerator(r), "/", denominator(r))
end
