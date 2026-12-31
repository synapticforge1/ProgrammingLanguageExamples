# Rosetta Code: Gauss-Jordan matrix inversion - https://rosettacode.org/wiki/Gauss-Jordan_matrix_inversion
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data and output format (main_py.py: the two matrices A and B, numpy-style brackets, one space between width-10 values; the inv(A), I / A and random-matrix test lines are left out). See ATTRIBUTION.md.
using LinearAlgebra # for I
using Printf

function gaussjordan(A::Matrix)
    size(A, 1) == size(A, 2) || throw(ArgumentError("A must be square matrix"))
    n = size(A, 1)
    M = [convert(Matrix{float(eltype(A))}, A) I]
    i = 1
    local tmp = Vector{eltype(M)}(undef, 2n)
    # forward
    while i ≤ n
        if M[i, i] ≈ 0.0
            local j = i + 1
            while j ≤ n && M[j, i] ≈ 0.0
                j += 1
            end
            if j ≤ n
                tmp     .= M[i, :]
                M[i, :] .= M[j, :]
                M[j, :] .= tmp
            else
                throw(ArgumentError("matrix is singular, cannot compute the inverse"))
            end
        end
        for j in (i + 1):n
            M[j, :] .-= M[j, i] / M[i, i] .* M[i, :]
        end
        i += 1
    end
    i = n
    # backward
    while i ≥ 1
        if M[i, i] ≈ 0.0
            local j = i - 1
            while j ≥ 1 && M[j, i] ≈ 0.0
                j -= 1
            end
            if j ≥ 1
                tmp     .= M[i, :]
                M[i, :] .= M[j, :]
                M[j, :] .= tmp
            else
                throw(ArgumentError("matrix is singular, cannot compute the inverse"))
            end
        end
        for j in (i - 1):-1:1
            M[j, :] .-= M[j, i] / M[i, i] .* M[i, :]
        end
        i -= 1
    end
    M ./= diag(M) # normalize
    return M[:, n+1:2n]
end

function show(title, M)
    println(title)
    println()
    n = size(M, 1)
    for i in 1:n
        print(i == 1 ? "[[" : " [")
        print(join([@sprintf("%10.6f", M[i, j]) for j in 1:size(M, 2)], " "))
        println(i == n ? "]]" : "]")
    end
    println()
end

show("Inverse of A is :", gaussjordan([1 2 3; 4 1 6; 7 8 9]))
show("Inverse of B is :", gaussjordan([2 -1 0; -1 2 -1; 0 -1 2]))
