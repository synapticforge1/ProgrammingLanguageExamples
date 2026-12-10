# Rosetta Code: Letter frequency - https://rosettacode.org/wiki/Letter_frequency
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data (no DataStructures package). See ATTRIBUTION.md.
function letterfreq(file::AbstractString; fltr::Function=(_) -> true)
    counts = Dict{Char,Int}()
    for c in filter(fltr, lowercase(read(file, String)))
        counts[c] = get(counts, c, 0) + 1
    end
    sort(collect(counts))
end

for (c, n) in letterfreq("rsc/unixdict.txt"; fltr=c -> 'a' <= c <= 'z')
    println("$c=$n")
end
