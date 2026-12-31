# Rosetta Code: Arbitrary-precision integers (included) - https://rosettacode.org/wiki/Arbitrary-precision_integers_(included)
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared output (main_py.py's line). See ATTRIBUTION.md.
bigstr = string(BigInt(5)^4^3^2)
println("5**4**3**2 = ", bigstr[1:20], "...", bigstr[end-19:end], " and has ", length(bigstr), " digits")
