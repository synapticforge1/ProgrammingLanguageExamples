# Rosetta Code: Singular value decomposition - https://rosettacode.org/wiki/Singular_value_decomposition
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data and output format (the two matrices of main_py.py, built in instead of read from stdin; each value rounded to 14 significant digits with @sprintf %.14g, D74). See ATTRIBUTION.md.
# The library svd of the Rosetta Code solution is kept (thin factors); convention shared by every language: singular values descending, and the first component of each column of U larger than 1e-9 in size is positive (the same column of V flips with it).
using LinearAlgebra
using Printf

# %.14g, plus ".0" on a whole number (Python's repr)
function fmt(x)
    s = @sprintf("%.14g", x)
    return occursin('.', s) || occursin('e', s) ? s : s * ".0"
end

rowtext(r) = "[" * join(fmt.(r), ", ") * "]"

function testsvd(arr::Matrix{Float64}, idx::Int)
    rows, cols = size(arr)
    F = svd(arr)
    U = copy(F.U)
    Vt = copy(F.Vt)
    for k in 1:length(F.S)
        first = 0.0
        for x in U[:, k]
            if abs(x) > 1e-9
                first = x
                break
            end
        end
        if first < 0
            U[:, k] .*= -1
            Vt[k, :] .*= -1
        end
    end
    idx > 1 && println()
    println("A ($rows x $cols):")
    for i in 1:rows
        println(rowtext(arr[i, :]))
    end
    println("\nU Factor:")
    for i in 1:size(U, 1)
        println(rowtext(U[i, :]))
    end
    println("\nSingular Values:")
    println(rowtext(F.S))
    println("\nVT Factor:")
    for i in 1:size(Vt, 1)
        println(rowtext(Vt[i, :]))
    end
    err = maximum(abs.(U * Diagonal(F.S) * Vt - arr))
    println("\nU * Sigma * VT reproduces A: ", err < 1e-12 ? "yes" : "no")
end

testsvd([3.0 0.0; 4.0 5.0], 1)
testsvd([1.0 2.0; 4.0 5.0; 5.0 3.0], 2)
