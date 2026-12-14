# Rosetta Code: Associative array/Creation - https://rosettacode.org/wiki/Associative_array/Creation
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
struct Triple
    gold::Int
    silver::Int
    bronze::Int
end

# create a Dict from a list of key => value pairs
olympic_medals = Dict("United States" => Triple(1072, 859, 749),
                      "Soviet Union" => Triple(473, 376, 355))
olympic_medals["Great Britain"] = Triple(246, 276, 284)   # add an element
olympic_medals["Germany"] = Triple(252, 260, 270)

# a Dict is unordered, so print in the insertion order
for country in ["United States", "Soviet Union", "Great Britain", "Germany"]
    t = olympic_medals[country]
    println("$country: Triple(gold=$(t.gold), silver=$(t.silver), bronze=$(t.bronze))")
end
