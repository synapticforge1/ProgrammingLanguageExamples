# Rosetta Code: Multi-dimensional array - https://rosettacode.org/wiki/Multi-dimensional_array
# Transliterated from main_py.py (the Rosetta Code Julia solution shows the 4-D array task, which the shared output does not cover). Task text: GFDL 1.3. See ATTRIBUTION.md.
# A 2-D array kept in one flat vector; `fortran` selects column-major (order='F') storage.
# (Julia's own Array is column-major; the flat layout is spelled out here to show both orders.)
struct Matrix
    data::Vector{Int}
    rows::Int
    cols::Int
    fortran::Bool
end

# i and j are 0-based, as in NumPy
get(m::Matrix, i, j) = m.data[(m.fortran ? j * m.rows + i : i * m.cols + j) + 1]

formatvec(v) = "[" * join(v, " ") * "]"

function printmatrix(name, m::Matrix)
    println("$name:")
    for i in 0:m.rows-1
        row = [get(m, i, j) for j in 0:m.cols-1]
        println((i == 0 ? "[" : " ") * formatvec(row) * (i == m.rows - 1 ? "]" : ""))
    end
    println()
end

# a.reshape(-1): row by row (C order)
reshape_c(m::Matrix) = [get(m, i, j) for i in 0:m.rows-1 for j in 0:m.cols-1]

# a.reshape(-1, order='F'): column by column
reshape_order_f(m::Matrix) = [get(m, i, j) for j in 0:m.cols-1 for i in 0:m.rows-1]

a = Matrix([1, 2, 3, 4], 2, 2, false)  # stored 1 2 3 4, row-major
b = Matrix([1, 3, 2, 4], 2, 2, true)   # same values, stored column-major

printmatrix("a", a)
printmatrix("b", b)
println("reshaped a:\n", formatvec(reshape_c(a)), "\n")
println("reshaped b:\n", formatvec(reshape_c(b)), "\n")
println("reshaped b order a:\n", formatvec(reshape_order_f(b)))
