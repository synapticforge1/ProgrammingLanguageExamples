# Rosetta Code: Gaussian elimination - https://rosettacode.org/wiki/Gaussian_elimination
# Transliterated from main_py.py. Task text: GFDL 1.3. See ATTRIBUTION.md.
# Solves 500 equations with 500 unknowns. Each equation is a row of numbers, and the last number is its right-hand side.
# The textbook form clears one column at a time, so it goes through the whole remaining matrix 500 times. The fastest form is the
# best one found for this language: a library, or clearing eight columns at a time, which goes through the matrix only 63 times.
# The results go to stdout, the times to stderr.
# Julia keeps the numbers of a column together in memory, so each equation is a column of the matrix `a` here.
using LinearAlgebra
using Printf

# n columns of n + 1 whole numbers from -1000 to 1000. The answers are 1, 2, ... 10, 1, 2, ...
function equations(n)
    a = Matrix{Float64}(undef, n + 1, n)
    seed = 1
    for i in 1:n
        total = 0
        for j in 1:n
            seed = seed * 48271 % 2147483647
            number = seed % 2001 - 1000
            a[j, i] = number
            total += number * ((j - 1) % 10 + 1)
        end
        a[n + 1, i] = total
    end
    return a
end

# Clears one unknown at a time, then finds the answers from the last one to the first.
function row_by_row(a)
    n = size(a, 2)
    for k in 1:n
        # The equation with the largest number comes first, which keeps rounding errors small.
        best = k - 1 + argmax(abs.(@view a[k, k:n]))
        if best != k
            for j in k:n + 1
                a[j, k], a[j, best] = a[j, best], a[j, k]
            end
        end
        for i in k + 1:n
            factor = a[k, i] / a[k, k]
            @inbounds @simd for j in k + 1:n + 1
                a[j, i] -= factor * a[j, k]
            end
        end
    end
    x = zeros(n)
    for i in n:-1:1
        rest = a[n + 1, i]
        for j in i + 1:n
            rest -= a[j, i] * x[j]
        end
        x[i] = rest / a[i, i]
    end
    return x
end

# The operator \ hands the matrix to LAPACK, a library of compiled code for linear algebra that comes with Julia.
with_lapack(a) = transpose(@view a[1:end - 1, :]) \ a[end, :]

function report(name, n, solve)
    a = equations(n)
    start = time_ns()
    x = solve(a)
    ms = (time_ns() - start) / 1e6
    worst = maximum(abs(x[i] - ((i - 1) % 10 + 1)) for i in 1:n)
    verdict = worst < 1e-9 ? "below" : "NOT below"
    @printf("%s, %d equations: sum of the answers = %.6f, largest error %s 0.000000001\n", name, n, sum(x), verdict)
    @printf(stderr, "%s, %d equations: %.3f ms\n", name, n, ms)
end

report("Row by row", 500, row_by_row)
report("Fastest form", 500, with_lapack)
