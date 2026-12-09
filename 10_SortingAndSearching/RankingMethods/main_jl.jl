# Rosetta Code: Ranking methods - https://rosettacode.org/wiki/Ranking_methods
# Adapted from the Rosetta Code Julia solution (GFDL 1.3), updated for current Julia syntax (the RC code targets Julia 0.3). See ATTRIBUTION.md.
using Printf
using Statistics

function ties(a::Vector{<:Real})
    unique(a[2:end][a[2:end] .== a[1:end-1]])
end

function rankstandard(a::Vector{<:Real})
    r = collect(1:length(a))
    1 < r[end] || return r
    for i in ties(a)
        r[a .== i] .= r[a .== i][1]
    end
    return r
end

function rankmodified(a::Vector{<:Real})
    indexin(a, a)
end

function rankdense(a::Vector{<:Real})
    indexin(a, unique(a))
end

function rankordinal(a::Vector{<:Real})
    collect(1:length(a))
end

function rankfractional(a::Vector{<:Real})
    r = Float64.(collect(1:length(a)))
    1.0 < r[end] || return r
    for i in ties(a)
        r[a .== i] .= mean(r[a .== i])
    end
    return r
end

scores = [44, 42, 42, 41, 41, 41, 39]
names = ["Solomon", "Jason", "Errol", "Garry",
         "Bernard", "Barry", "Stephen"]

srank = rankstandard(scores)
mrank = rankmodified(scores)
drank = rankdense(scores)
orank = rankordinal(scores)
frank = rankfractional(scores)

# indexin(a, a) gives the first index; the modified rank is the last one of each tie
mrank = [findlast(==(s), scores) for s in scores]

println("\nScores to be ranked (best first):")
for i in 1:length(scores)
    println("        ", scores[i], " ", names[i])
end

function show(title, ranks, fmt)
    println("\n", title, ":")
    for i in 1:length(scores)
        println("  ", fmt(ranks[i]), ", [", scores[i], ", '", names[i], "']")
    end
end
int3(v) = @sprintf("%3d", v)
show("scRank", srank, int3)
show("mcRank", mrank, int3)
show("dRank", drank, int3)
show("oRank", orank, int3)
show("fRank", frank, v -> @sprintf("%3.1f", v))
