# Rosetta Code: Textonyms - https://rosettacode.org/wiki/Textonyms
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data and to current Julia syntax. See ATTRIBUTION.md.
const LOCAL_PATH = "rsc/unixdict.txt"
const DIGITS = "22233344455566677778889999"

# digit text of a word, or nothing when it has a character outside a-z
function tcode(w::AbstractString)
    all(c -> 'a' <= c <= 'z', w) || return nothing
    return join(DIGITS[c - 'a' + 1] for c in w)
end

function tpad(path)
    tnym = Dict{String,Vector{String}}()
    total = 0
    for w in split(lowercase(read(path, String)))
        total += 1
        t = tcode(w)
        t === nothing && continue
        push!(get!(tnym, t, String[]), String(w))
    end
    return tnym, total
end

tnym, total = tpad(LOCAL_PATH)
println("Read ", total, " words from '", LOCAL_PATH, "'")
println()
println("There are ", sum(length, values(tnym)), " words in ", LOCAL_PATH, " which can be represented by the Textonyms mapping.")
println("They require ", length(tnym), " digit combinations to represent them.")
println(count(v -> length(v) > 1, values(tnym)), " digit combinations represent Textonyms.")
most = maximum(length, values(tnym))
println()
println("The numbers mapping to the most words map to ", most, " words each:")
for k in sort([k for (k, v) in tnym if length(v) == most])
    println("  ", k, " maps to: ", join(tnym[k], ", "))
end

# Fixed moves instead of reading the keyboard, so the output is deterministic
for move in ["269", "paw", "home", "12", "9999999999", ""]
    println()
    println("Type a number or a word to get the translation and textonyms: ", move)
    inp = lowercase(strip(move))
    if isempty(inp)
        println("Thank you")
        break
    end
    if all(c -> '2' <= c <= '9', inp)
        if haskey(tnym, inp)
            println("  Number ", inp, " has the following textonyms in the dictionary: ", join(tnym[inp], ", "))
        else
            println("  Number ", inp, " has no textonyms in the dictionary.")
        end
    elseif (num = tcode(inp)) !== nothing
        words = get(tnym, num, String[])
        println("  Word ", inp, " is", inp in words ? "" : "n't", " in the dictionary and is number ", num, " with textonyms: ", join(words, ", "))
    else
        println("  I don't understand '", inp, "'")
    end
end
