# Rosetta Code: Cramer's rule - https://rosettacode.org/wiki/Cramer's_rule
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data and output format (each value rounded to 14 significant digits with @sprintf %.14g, D74). See ATTRIBUTION.md.
using LinearAlgebra
using Printf

# %.14g (D74), plus ".0" on a whole number (Python's repr)
function fmt(x)
    s = @sprintf("%.14g", x)
    return occursin('.', s) || occursin('e', s) ? s : s * ".0"
end

function cramersolve(A::Matrix, b::Vector)
    return collect(begin B = copy(A); B[:, i] = b; det(B) end for i in eachindex(b)) ./ det(A)
end

const A = [2 -1  5  1
           3  2  2 -6
           1  3  3 -1
           5 -2 -3  3]

const b = [-3, -32, -47, 49]

w, x, y, z = cramersolve(A, b)
println("w = ", fmt(w), ", x = ", fmt(x), ", y = ", fmt(y), ", z = ", fmt(z))
