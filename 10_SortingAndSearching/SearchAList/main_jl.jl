# Rosetta Code: Search a list - https://rosettacode.org/wiki/Search_a_list
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
"""
    Find the index of a string (needle) in an indexable, ordered collection of strings
    (haystack). Raise an exception if the needle is missing.
    If there is more than one occurrence then return the smallest index to the needle.
"""
function findfirstwiththrow(needle::String, haystack::AbstractVector{String})
    idx = findfirst(isequal(needle), haystack)
    if idx === nothing
        throw(ArgumentError("$needle is not in haystack"))
    end
    return idx
end

haystack = ["Zig", "Zag", "Wally", "Ronald", "Bush", "Krusty", "Charlie", "Bush", "Bozo"]
for needle in ["Washington", "Bush"]
    try
        # Julia indexes from 1; print the 0-based index used by the other languages
        println(findfirstwiththrow(needle, haystack) - 1, " ", needle)
    catch e
        println(e.msg)
    end
end
