# Rosetta Code: Cholesky decomposition - https://rosettacode.org/wiki/Cholesky_decomposition
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data and the output format of main_py.py. See ATTRIBUTION.md. The RC data had typos (5 for -5, a wrong first row of b); the test matrices are those of main_py.py.
using LinearAlgebra
using Printf

a = [25.0 15.0 -5.0; 15.0 18.0 0.0; -5.0 0.0 11.0]
b = [18.0 22.0 54.0 42.0; 22.0 70.0 86.0 62.0; 54.0 86.0 174.0 134.0; 42.0 62.0 134.0 106.0]

function show(m)
    for i in 1:size(m, 1)
        println(join([@sprintf("%9.5f", m[i, j]) for j in 1:size(m, 2)], ", "))
    end
end

for (n, m) in enumerate((a, b))
    println("Test ", n, ": ")
    show(m)
    println()
    println("Lower Cholesky ", n, ": ")
    show(Matrix(cholesky(Symmetric(m, :L)).L))
    n == 1 && println()
end
