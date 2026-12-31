# Rosetta Code: LU decomposition - https://rosettacode.org/wiki/LU_decomposition
# Transliterated from main_py.py (Rosetta Code has no Julia solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
using Printf

function matrix_multiply(a, b)
    rows1, cols1 = size(a)
    rows2, cols2 = size(b)
    cols1 == rows2 || error("Matrix dimensions do not match for multiplication")
    result = zeros(rows1, cols2)
    for i in 1:rows1
        for j in 1:cols2
            for k in 1:rows2
                result[i, j] += a[i, k] * b[k, j]
            end
        end
    end
    return result
end

function pivotize(m)
    n = size(m, 1)
    im = zeros(n, n)
    for i in 1:n
        im[i, i] = 1.0
    end
    for i in 1:n
        max_val = m[i, i]
        row = i
        for j in i:n
            if m[j, i] > max_val
                max_val = m[j, i]
                row = j
            end
        end
        if i != row
            im[i, :], im[row, :] = im[row, :], im[i, :]
        end
    end
    return im
end

function lu_decompose(a)
    n = size(a, 1)
    l = zeros(n, n)
    u = zeros(n, n)
    p = pivotize(a)
    a2 = matrix_multiply(p, a)
    for j in 1:n
        l[j, j] = 1.0
        for i in 1:j
            s1 = 0.0
            for k in 1:i-1
                s1 += u[k, j] * l[i, k]
            end
            u[i, j] = a2[i, j] - s1
        end
        for i in j:n
            s2 = 0.0
            for k in 1:j-1
                s2 += u[k, j] * l[i, k]
            end
            l[i, j] = (a2[i, j] - s2) / u[j, j]
        end
    end
    return l, u, p
end

# the title, then each row as "[ a  b  c ]" with every value formatted by the printf pattern f
function print_matrix(title, m, f)
    println("\n", title)
    pat = Printf.Format(f)
    for i in 1:size(m, 1)
        println("[ ", join([Printf.format(pat, m[i, j]) for j in 1:size(m, 2)], "  "), " ]")
    end
end

a1 = Float64[1 3 5; 2 4 7; 1 1 0]
l1, u1, p1 = lu_decompose(a1)
println("EXAMPLE 1:-")
print_matrix("A:", a1, "%1.0f")
print_matrix("L:", l1, "%7.5f")
print_matrix("U:", u1, "%8.5f")
print_matrix("P:", p1, "%1.0f")

a2 = Float64[11 9 24 2; 1 5 2 6; 3 17 18 1; 2 5 7 1]
l2, u2, p2 = lu_decompose(a2)
println("\nEXAMPLE 2:-")
print_matrix("A:", a2, "%2.0f")
print_matrix("L:", l2, "%7.5f")
print_matrix("U:", u2, "%8.5f")
print_matrix("P:", p2, "%1.0f")
