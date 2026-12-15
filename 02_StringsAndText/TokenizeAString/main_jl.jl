# Rosetta Code: Tokenize a string - https://rosettacode.org/wiki/Tokenize_a_string
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
s = "Hello,How,Are,You,Today"
a = split(s, ",")
t = join(a, ".")

println(t)
