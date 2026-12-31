# Rosetta Code: Gaussian elimination - https://rosettacode.org/wiki/Gaussian_elimination
# Transliterated from main_py.py (the Rosetta Code Julia solution is the one-line A \ b, a different elimination, whose last digits differ, so every language follows main_py.py). Task text: GFDL 1.3. See ATTRIBUTION.md.
# The unused permutation sign d is left out.
using Printf

# %.14g (D74), plus ".0" on a whole number (Python's repr)
function fmt(x)
    s = @sprintf("%.14g", x)
    return occursin('.', s) || occursin('e', s) ? s : s * ".0"
end

# Lower Upper Decomposition (in place); nothing for a singular matrix
function ludcmp!(A)
    n = size(A, 1)
    idx = zeros(Int, n)  # Output vector with row permutations from partial pivoting
    vv = zeros(n)        # Scaling information
    for i in 1:n
        max = 0.0
        for j in 1:n
            temp = abs(A[i, j])
            if temp > max
                max = temp
            end
        end
        max == 0 && return nothing  # Singular Matrix!
        vv[i] = 1 / max  # Scaling
    end
    tiny = 1e-20  # in case pivot element is zero
    i = 1
    while true
        for j in 1:i-1
            sum = A[j, i]
            for k in 1:j-1
                sum -= A[j, k] * A[k, i]
            end
            A[j, i] = sum
        end
        jmax = 1
        max = 0.0
        for j in i:n
            sum = A[j, i]
            for k in 1:i-1
                sum -= A[j, k] * A[k, i]
            end
            A[j, i] = sum
            temp = vv[j] * abs(sum)
            if temp >= max
                max = temp
                jmax = j
            end
        end
        if i <= jmax
            for j in 1:n
                temp = A[jmax, j]
                A[jmax, j] = A[i, j]
                A[i, j] = temp
            end
            vv[jmax] = vv[i]
        end
        idx[i] = jmax
        i == n && break
        temp = A[i, i]
        if temp == 0
            temp = tiny
            A[i, i] = temp
        end
        temp = 1 / temp
        for j in i+1:n
            A[j, i] *= temp
        end
        i += 1
    end
    return idx
end

# Lower Upper Back Substitution: solves A*x = b in place (b becomes x)
function lubksb!(A, idx, b)
    n = length(idx)
    ii = 0
    for i in 1:n
        ix = idx[i]
        sum = b[ix]
        b[ix] = b[i]
        if ii > 0
            for j in ii:i-1
                sum -= A[i, j] * b[j]
            end
        elseif sum != 0
            ii = i
        end
        b[i] = sum
    end
    for i in n:-1:1
        sum = b[i]
        for j in i+1:n
            sum -= A[i, j] * b[j]
        end
        b[i] = sum / A[i, i]
    end
    return b
end

A = [
    1.00 0.00 0.00  0.00  0.00   0.00
    1.00 0.63 0.39  0.25  0.16   0.10
    1.00 1.26 1.58  1.98  2.49   3.13
    1.00 1.88 3.55  6.70 12.62  23.80
    1.00 2.51 6.32 15.88 39.90 100.28
    1.00 3.14 9.87 31.01 97.41 306.02
]
b = [-0.01, 0.61, 0.91, 0.99, 0.60, 0.02]
idx = ludcmp!(A)
if idx !== nothing
    lubksb!(A, idx, b)
    println("[", join(map(fmt, b), ", "), "]")
end
