# Rosetta Code: Word ladder - https://rosettacode.org/wiki/Word_ladder
# Adapted from the Rosetta Code Julia solution (GFDL 1.3), updated to read rsc/unixdict.txt and print one ladder per pair in the shared format. See ATTRIBUTION.md.
const dict = Set(split(read("rsc/unixdict.txt", String), r"\s+"))

function targeted_mutations(str::AbstractString, target::AbstractString)
    working, tried = [[str]], Set{String}()
    while all(a -> a[end] != target, working)
        newworking = Vector{Vector{String}}()
        for arr in working
            s = arr[end]
            push!(tried, s)
            for j in 1:length(s), c in 'a':'z'
                w = s[1:j-1] * c * s[j+1:end]
                if w in dict && !(w in tried)
                    push!(newworking, [arr; w])
                end
            end
        end
        isempty(newworking) && return [["This cannot be done."]]
        working = newworking
    end
    return filter(a -> a[end] == target, working)
end

# The search finds every shortest ladder; print the one that comes first in word-list order.
for (a, b) in (("boy", "man"), ("girl", "lady"), ("john", "jane"), ("alien", "drool"), ("child", "adult"))
    ladders = targeted_mutations(a, b)
    if ladders[1][1] == "This cannot be done."
        println(a, " can not be turned into ", b)
    else
        println(join(minimum(ladders), " -> "))
    end
end
