# Rosetta Code: Vector products - https://rosettacode.org/wiki/Vector_products
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md. The @show printing is replaced by the format of main_py.py.
using LinearAlgebra

const a = [3, 4, 5]
const b = [4, 3, 5]
const c = [-5, -12, -13]

show_vec(v) = "(" * join(v, ", ") * ")"

println("a = ", show_vec(a), ";  b = ", show_vec(b), ";  c = ", show_vec(c))
println("a . b = ", a ⋅ b)
println("a x b = ", show_vec(a × b))
println("a . (b x c) = ", a ⋅ (b × c))
println("a x (b x c) = ", show_vec(a × (b × c)))
