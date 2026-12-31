# Rosetta Code: QR decomposition - https://rosettacode.org/wiki/QR_decomposition
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
# Task 2 (polynomial regression) uses the same QR factorization through the `\` operator; values print rounded to 6 decimals in Python repr form (D74).
using LinearAlgebra
using Printf

function fmt(x)
    s = @sprintf("%.6f", x)
    while endswith(s, "0") && !endswith(s, ".0")
        s = s[1:end-1]
    end
    return s == "-0.0" ? "0.0" : s
end

function show_rows(m)
    for i in 1:size(m, 1)
        println("[", join([fmt(m[i, j]) for j in 1:size(m, 2)], " "), "]")
    end
end

Q, R = qr([12 -51 4; 6 167 -68; -4 24 -41])
println("q:")
show_rows(Matrix(Q))
println("r:")
show_rows(Matrix(R))

# task 2: use qr decomp for polynomial regression example
x = [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10]
y = [1, 6, 17, 34, 57, 86, 121, 162, 209, 262, 321]
A = [float(xi)^j for xi in x, j in 0:2]
println("\npolyfit:")
show_rows(reshape(qr(A) \ float.(y), 1, :))
