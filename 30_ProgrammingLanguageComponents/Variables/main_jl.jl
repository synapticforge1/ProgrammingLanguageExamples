# Rosetta Code: Variables - https://rosettacode.org/wiki/Variables
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
# datatypes are inferred dynamically
example1 = 3        # x is inferred as Int
example2 = 3.0      # x = 1.0  # x is Float64
example3 = true
example4 = "hello"  # x = "a"  # double quotes make a string
println(example1, " ", example2, " ", example3 ? "True" : "False", " ", example4)

example1 = "goodbye"   # the variable now refers to a String
println(example1, " ", example2, " ", example3 ? "True" : "False", " ", example4)
