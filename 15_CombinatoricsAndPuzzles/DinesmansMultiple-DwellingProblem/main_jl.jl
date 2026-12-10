# Rosetta Code: Dinesman's multiple-dwelling problem - https://rosettacode.org/wiki/Dinesman's_multiple-dwelling_problem
# Adapted from the Rosetta Code Julia solution (GFDL 1.3), updated to use a local permutations function (Combinatorics is not in the standard library). See ATTRIBUTION.md.
function permutations(v::Vector)
    length(v) <= 1 && return [copy(v)]
    out = typeof(v)[]
    for i in eachindex(v)
        rest = v[[j for j in eachindex(v) if j != i]]
        for p in permutations(rest)
            push!(out, vcat(v[i], p))
        end
    end
    return out
end

function solve(n::Vector{<:AbstractString}, pred::Vector{<:Function})
    rst = typeof(n)[]
    for candidate in permutations(n)
        if all(p(candidate) for p in pred)
            push!(rst, candidate)
        end
    end
    return rst
end

Names = ["Baker", "Cooper", "Fletcher", "Miller", "Smith"]
predicates = [
    (s) -> last(s) != "Baker",
    (s) -> first(s) != "Cooper",
    (s) -> first(s) != "Fletcher" && last(s) != "Fletcher",
    (s) -> findfirst(==("Miller"), s) > findfirst(==("Cooper"), s),
    (s) -> abs(findfirst(==("Smith"), s) - findfirst(==("Fletcher"), s)) != 1,
    (s) -> abs(findfirst(==("Cooper"), s) - findfirst(==("Fletcher"), s)) != 1]

solutions = solve(Names, predicates)
for sol in solutions
    for name in Names
        println(name, " ", findfirst(==(name), sol))
    end
end
