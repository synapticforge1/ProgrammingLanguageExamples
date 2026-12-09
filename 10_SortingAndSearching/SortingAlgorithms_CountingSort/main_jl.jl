# Rosetta Code: Sorting algorithms/Counting sort - https://rosettacode.org/wiki/Sorting_algorithms/Counting_sort
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
function countsort(a::Vector{T}) where T<:Integer
    lo, hi = extrema(a)
    b = zeros(T, length(a))
    cnt = zeros(T, hi - lo + 1)
    for i in a
        cnt[i-lo+1] += 1
    end
    z = 1
    for i in lo:hi
        while cnt[i-lo+1] > 0
            b[z] = i
            z += 1
            cnt[i-lo+1] -= 1
        end
    end
    return b
end

sort_array!(a) = copyto!(a, countsort(a))

a = [4, 65, 2, -31, 0, 99, 2, 83, 782, 1]
println(join(a, " "))
sort_array!(a)
println(join(a, " "))
