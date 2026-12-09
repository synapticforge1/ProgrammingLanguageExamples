using Pkg
Pkg.add("LinearAlgebra")
using LinearAlgebra
A = [12 -51 4; 6 167 -68; -4 24 -41]
Q, R = qr(A)
@show Q
@show R
