# Rosetta Code: Sorting algorithms/Stooge sort - https://rosettacode.org/wiki/Sorting_algorithms/Stooge_sort
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
function stoogesort!(a::Array, i::Int=1, j::Int=length(a))
    if a[j] < a[i]
        a[[i, j]] = a[[j, i]];
    end

    if (j - i) > 1
        t = (j - i + 1) ÷ 3
        a = stoogesort!(a, i,     j - t)
        a = stoogesort!(a, i + t, j)
        a = stoogesort!(a, i,     j - t)
    end

    return a
end

x = [4, 65, 2, -31, 0, 99, 2, 83, 782, 1]
println(join(x, " "))
stoogesort!(x)
println(join(x, " "))
