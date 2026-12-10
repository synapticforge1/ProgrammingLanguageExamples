# Rosetta Code: Ordered partitions - https://rosettacode.org/wiki/Ordered_partitions
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
# The solution used the Combinatorics package; permutations (lexicographic order) is written out here.
function permutations(v)
    n = length(v)
    n <= 1 && return [copy(v)]
    result = Vector{Vector{Int}}()
    for i in 1:n
        rest = v[[j for j in 1:n if j != i]]
        for p in permutations(rest)
            push!(result, vcat(v[i], p))
        end
    end
    result
end

function masked(mask, lis)
    combos = []
    idx = 1
    for step in mask
        if(step < 1)
            push!(combos, Int[])
        else
            push!(combos, sort(lis[idx:idx+step-1]))
            idx += step
        end
    end
    combos
end

function orderedpartitions(mask)
    tostring(masklis) = "[" * join(["[" * join(b, ", ") * "]" for b in masklis], ", ") * "]"
    join(["    " * tostring(lis) for lis in unique([masked(mask, p)
                        for p in permutations(collect(1:sum(mask)))])], "\n")
end

println("Tests of the partitions function:")
for mask in ([2, 0, 2], [1, 1, 1])
    println("\npartitions([", join(mask, ", "), "]) -> \n")
    println(orderedpartitions(mask))
end
