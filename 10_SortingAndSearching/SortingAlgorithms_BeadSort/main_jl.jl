# Rosetta Code: Sorting algorithms/Bead sort - https://rosettacode.org/wiki/Sorting_algorithms/Bead_sort
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
function beadsort(a::Vector{<:Integer})
    lo, hi = extrema(a)
    lo < 1 && throw(DomainError("Sort elements must be > 0"))
    len = length(a)
    abacus = falses(len, hi)
    for (i, v) in enumerate(a)
       abacus[i, 1:v] .= true
    end
    for i in 1:hi
        v = sum(abacus[:, i])
        if v < len
            abacus[1:end-v, i] .= false
            abacus[end-v+1:end, i] .= true
        end
    end
    return collect(eltype(a), sum(abacus[i,:]) for i in 1:len)
end

v = [5, 3, 1, 7, 4, 1, 1, 20]
println(join(v, " "))
println(join(beadsort(v), " "))
