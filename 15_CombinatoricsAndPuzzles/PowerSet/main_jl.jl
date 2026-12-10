# Rosetta Code: Power set - https://rosettacode.org/wiki/Power_set
# Adapted from the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
repr_sets(r) = "[" * join(["[" * join(x, ", ") * "]" for x in r], ", ") * "]"

function powerset(x::Vector{T})::Vector{Vector{T}} where T
    result = Vector{T}[[]]
    for elem in x
        println("r: ", rpad(repr_sets(result), 55), " e: ", elem)
        for j in eachindex(result)
            push!(result, [result[j]; elem])
        end
    end
    result
end

s = [0, 1, 2, 3]
r = powerset(s)
println("\npowersetlist([", join(s, ", "), "]) =\n  ", repr_sets(r))
