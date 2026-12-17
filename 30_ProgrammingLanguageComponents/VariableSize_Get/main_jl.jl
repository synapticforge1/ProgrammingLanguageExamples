# Rosetta Code: Variable size/Get - https://rosettacode.org/wiki/Variable_size/Get
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to a script that prints the results. See ATTRIBUTION.md.
println("sizeof(Int8) = ", sizeof(Int8))
t = 1
println("sizeof(t) = ", sizeof(t))
println("sizeof(Float64) = ", sizeof(Float64))
println("sizeof(Char) = ", sizeof(Char))
println("sizeof(Int128) = ", sizeof(Int128))
println("sizeof(Int[1, 2, 3]) = ", sizeof(Int[1, 2, 3]))
println("sizeof(\"Rosetta\") = ", sizeof("Rosetta"))
