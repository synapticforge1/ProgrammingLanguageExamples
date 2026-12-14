# Rosetta Code: Associative array/Iteration - https://rosettacode.org/wiki/Associative_array/Iteration
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data (a vector of pairs keeps insertion order; Dict iteration order is unspecified). See ATTRIBUTION.md.
dict = ["hello" => 13, "world" => 31, "!" => 71]

# iterating over key-value pairs:
for (key, value) in dict
    println("key = $key, value = $value")
end

# iterating over keys:
for key in first.(dict)
    println("key = $key")
end
for key in map(first, dict)
    println("key = $key")
end

# iterating over values:
for value in last.(dict)
    println("value = $value")
end
