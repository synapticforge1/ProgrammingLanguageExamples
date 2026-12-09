# Rosetta Code: Sorting algorithms/Selection sort - https://rosettacode.org/wiki/Sorting_algorithms/Selection_sort
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
function selectionsort!(arr::Vector{<:Real})
    len = length(arr)
    if len < 2 return arr end
    for i in 1:len-1
        lmin, j = findmin(arr[i+1:end])
        if lmin < arr[i]
            arr[i+j] = arr[i]
            arr[i] = lmin
        end
    end
    return arr
end

v = [4, 65, 2, -31, 0, 99, 2, 83, 782, 1]
println(join(v, " "))
selectionsort!(v)
println(join(v, " "))
