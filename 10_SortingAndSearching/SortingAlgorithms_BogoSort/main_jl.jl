# Rosetta Code: Sorting algorithms/Bogosort - https://rosettacode.org/wiki/Sorting_algorithms/Bogosort
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
using Random: shuffle!

function bogosort!(arr::AbstractVector)
    while !issorted(arr)
        shuffle!(arr)
    end
    return arr
end

v = [4, 2, 5, 1, 3, 2]
println(join(v, " "))
println(join(bogosort!(v), " "))
