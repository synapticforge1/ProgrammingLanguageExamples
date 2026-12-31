# Rosetta Code: Conjugate transpose - https://rosettacode.org/wiki/Conjugate_transpose
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data and output of main_py.py. See ATTRIBUTION.md.
# Changed from the Rosetta Code code: the Rosetta Code Julia lines are only the operators (A', ishermitian, and isnormal/isunitary with
# exact ==), so the demonstration around them is written here: main_py.py's three matrices and its printing ("%g%+gj", right-aligned);
# the == in isnormal and isunitary became comparisons within 1e-14 per part, as main_py.py does (eye(A) = A^0 is kept; Julia 1.x has no eye).
using Printf, LinearAlgebra  # ishermitian lives in the LinearAlgebra standard library

nearsame(A, B) = all(abs.(real.(A) .- real.(B)) .< 1e-14) && all(abs.(imag.(A) .- imag.(B)) .< 1e-14)

eye(A) = A^0
isnormal(A) = size(A,1) == size(A,2) && nearsame(A'*A, A*A')
isunitary(A) = size(A,1) == size(A,2) && nearsame(A'*A, eye(A)) && nearsame(A*A', eye(A))

yn(b) = b ? "True" : "False"

function printm(comment, m)
    println(comment)
    fields = [@sprintf("%g%+gj", real(f), imag(f)) for f in m]
    width = maximum(length.(fields))
    for i in 1:size(m, 1)
        println(join([lpad(fields[i, j], width) for j in 1:size(m, 2)], ", "))
    end
end

x = sqrt(2.0) / 2
for A in (ComplexF64[3 2+1im; 2-1im 1],
          ComplexF64[1 1 0; 0 1 1; 1 0 1],
          ComplexF64[x x 0; complex(0.0, -x) complex(0.0, x) 0; 0 0 1im])
    println()
    printm("Matrix:", A)
    ct = A'
    printm("Its conjugate transpose:", ct)
    println("Hermitian? ", yn(ishermitian(A)), ".")
    println("Normal?    ", yn(isnormal(A)), ".")
    println("Unitary?   ", yn(isunitary(A)), ".")
end
