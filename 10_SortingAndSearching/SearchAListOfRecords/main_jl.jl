# Rosetta Code: Search a list of records - https://rosettacode.org/wiki/Search_a_list_of_records
# Adapted from the Rosetta Code Julia solution (GFDL 1.3), updated for stdlib-only Julia (the RC code uses the DataFrames package, replaced here by two vectors). See ATTRIBUTION.md.
names = [
    "Lagos",
    "Cairo",
    "Kinshasa-Brazzaville",
    "Greater Johannesburg",
    "Mogadishu",
    "Khartoum-Omdurman",
    "Dar Es Salaam",
    "Alexandria",
    "Abidjan",
    "Casablanca",
]
population = [21.0, 15.2, 11.3, 7.55, 5.85, 4.98, 4.7, 4.58, 4.4, 3.98]

# the (one-based) index is printed zero-based like the other languages
println(findfirst(x -> x == "Dar Es Salaam", names) - 1)

idx = findfirst(x -> x < 5, population)
if idx === nothing
    println("(not found)")
else
    println(names[idx])
end

idx = findfirst(x -> startswith(x, "A"), names)
if idx === nothing
    println("(not found)")
else
    println(population[idx])
end
