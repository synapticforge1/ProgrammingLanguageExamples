# Rosetta Code: Sorting algorithms/Patience sort - https://rosettacode.org/wiki/Sorting_algorithms/Patience_sort
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
function patiencesort(list::Vector{T}) where T
    piles = Vector{Vector{T}}()
    for n in list
        if isempty(piles) ||
            (i = findfirst(pile -> n <= pile[end], piles)) ==  nothing
            push!(piles, [n])
        else
            push!(piles[i], n)
        end
    end
    mergesorted(piles)
end

function mergesorted(vecvec)
    lengths = map(length, vecvec)
    allsum = sum(lengths)
    sorted = similar(vecvec[1], allsum)
    for i in 1:allsum
        (val, idx) = findmin(map(x -> x[end], vecvec))
        sorted[i] = pop!(vecvec[idx])
        if isempty(vecvec[idx])
            deleteat!(vecvec, idx)
        end
    end
    sorted
end

a = [4, 65, 2, -31, 0, 99, 2, 83, 782, 1]
println(join(a, " "))
println(join(patiencesort(a), " "))
