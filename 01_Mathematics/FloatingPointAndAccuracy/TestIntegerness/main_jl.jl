# Rosetta Code: Test integerness - https://rosettacode.org/wiki/Test_integerness
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
py(b) = b ? "True" : "False"

println("[", join([py(isinteger(z)) for z in (1.0, 2, complex(3.0, 0.0), 4.1, complex(3, 4), complex(5.6, 0))], ", "), "]")

println(py(isinteger(25.000000)))
println(py(isinteger(24.999999)))
println(py(isinteger(25.000100)))
println(py(isinteger(-2.1e120)))
println(py(isinteger(-5e-2)))
println(py(isinteger(NaN)))
println(py(isinteger(Inf)))
println(py(isinteger(complex(5.0, 0.0))))
println(py(isinteger(complex(5, -5))))
