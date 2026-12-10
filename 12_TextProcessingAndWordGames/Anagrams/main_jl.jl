# Rosetta Code: Anagrams - https://rosettacode.org/wiki/Anagrams
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
const wordlistfile = "rsc/unixdict.txt"
const wordlist = readlines(wordlistfile)

wsort(word::AbstractString) = join(sort(collect(word)))

function anagram(wordlist::Vector{<:AbstractString})
    dict = Dict{String, Vector{String}}()
    order = String[]   # keys in first-seen order, so the output is deterministic
    for word in wordlist
        sorted = wsort(word)
        if !haskey(dict, sorted)
            dict[sorted] = String[]
            push!(order, sorted)
        end
        push!(dict[sorted], word)
    end
    wcnt = maximum(length, values(dict))
    return [dict[k] for k in order if length(dict[k]) == wcnt]
end

for group in anagram(wordlist)
    println("[", join(["'" * w * "'" for w in group], ", "), "]")
end
