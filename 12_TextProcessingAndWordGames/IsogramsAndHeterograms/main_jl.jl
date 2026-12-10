# Rosetta Code: Isograms and heterograms - https://rosettacode.org/wiki/Isograms_and_heterograms
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
function isogram(word)
    wchars, uchars = collect(word), unique(collect(word))
    ulen, wlen = length(uchars), length(wchars)
    (wlen == 1 || ulen == wlen) && return 1
    n = count(==(first(uchars)), wchars)
    return all(i -> count(==(uchars[i]), wchars) == n, 2:ulen) ? n : 0
end

words = split(lowercase(read("rsc/unixdict.txt", String)), r"\s+", keepempty = false)
orderlengthtuples = [(isogram(w), length(w), w) for w in words]

tcomp(x, y) = (x[1] != y[1] ? y[1] < x[1] : x[2] != y[2] ? y[2] < x[2] : x[3] < y[3])

nisograms = sort!(filter(t -> t[1] > 1, orderlengthtuples), lt = tcomp)
heterograms = sort!(filter(t -> t[1] == 1 && length(t[3]) > 10, orderlengthtuples), lt = tcomp)

pylist(v) = "[" * join(["'" * t[3] * "'" for t in v], ", ") * "]"

# One line per n, from the largest n down
for n in sort(unique(t[1] for t in nisograms), rev = true)
    group = filter(t -> t[1] == n, nisograms)
    println("(", length(group), ") ", n, "-isograms: ", pylist(group))
end
println("\n(", length(heterograms), ") heterograms with more than 10 chars:")
println(pylist(heterograms))
