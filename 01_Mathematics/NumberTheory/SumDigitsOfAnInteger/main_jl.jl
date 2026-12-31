# Rosetta Code: Sum digits of an integer - https://rosettacode.org/wiki/Sum_digits_of_an_integer
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
sumdigits(n, base=10) = sum(digits(abs(n), base=base))  # abs: the sign is dropped as main_py.py does

println(sumdigits(1))
println(sumdigits(12345))
println(sumdigits(-123045))
println(sumdigits(0xfe, 16))
println(sumdigits(0xf0e, 16))
