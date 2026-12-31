# Rosetta Code: Matrix multiplication - https://rosettacode.org/wiki/Matrix_multiplication
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data and output format (the matrices and the "[%8.2f, ...]" rows of main_py.py). See ATTRIBUTION.md.
using Printf

m1 = [-1.0 1.0 4.0; 6.0 -4.0 2.0; -3.0 5.0 0.0; 3.0 7.0 -2.0]
m2 = [-1.0 1.0 4.0 8.0; 6.0 9.0 10.0 2.0; 11.0 -4.0 5.0 -3.0]

p = m1 * m2   # product of a 4x3 by a 3x4
for i in 1:size(p, 1)
    println("[", join([@sprintf("%8.2f", p[i, j]) for j in 1:size(p, 2)], ", "), "]")
end
