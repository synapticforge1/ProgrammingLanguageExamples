# Rosetta Code: Ordered words - https://rosettacode.org/wiki/Ordered_words
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
lst = readlines("rsc/unixdict.txt")
filter!(issorted, lst)
filter!(x -> length(x) == maximum(length, lst), lst)
println.(lst)
