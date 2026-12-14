# Rosetta Code: Create a two-dimensional array at runtime - https://rosettacode.org/wiki/Create_a_two-dimensional_array_at_runtime
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
n = 4  # upper bound for dimension 1 (read with readline on the RC page)
m = 5  # upper bound for dimension 2

x = zeros(Int, n, m)
for i in 1:n, j in 1:m
    x[i, j] = i + j - 1   # setindex!, 1 + (i-1) + (j-1)
end

for i in 1:n
    println("[ ", join(x[i, :], ", "), " ]")
end

x = nothing  # Julia has no del command: rebind x and let the garbage collector reclaim it
