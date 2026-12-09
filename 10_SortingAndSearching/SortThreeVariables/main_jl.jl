# Rosetta Code: Sort three variables - https://rosettacode.org/wiki/Sort_three_variables
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
a, b, c = "lions, tigers, and", "bears, oh my!", "(from the \"Wizard of OZ\")"
println("Before: x = $a; y = $b; z = $c")
a, b, c = sort([a, b, c])
println("After:  x = $a; y = $b; z = $c")

a, b, c = 77444, -12, 0
println("Before: x = $a; y = $b; z = $c")
a, b, c = sort([a, b, c])
println("After:  x = $a; y = $b; z = $c")
