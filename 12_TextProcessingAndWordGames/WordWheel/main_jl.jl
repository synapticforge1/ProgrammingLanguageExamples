# Rosetta Code: Word wheel - https://rosettacode.org/wiki/Word_wheel
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
const wordarraylist = [[string(c) for c in w] for w in split(read("rsc/unixdict.txt", String), r"\s+")]

function wordwheel2(wheel, central)
    warr, maxlen = [string(c) for c in wheel], length(wheel)
    returnarraylist = filter(a -> 2 < length(a) <= maxlen && central in a &&
            all(c -> sum(x -> x == c, a) <= sum(x -> x == c, warr), a), wordarraylist)
    return join.(returnarraylist)
end

found = wordwheel2("ndeokgelw", "k")
println("Found ", length(found), " words:")
foreach(println, found)
