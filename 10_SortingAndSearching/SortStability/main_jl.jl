# Rosetta Code: Sort stability - https://rosettacode.org/wiki/Sort_stability
# Transliterated from main_c.c (Rosetta Code has no Julia solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Julia's default sort for small vectors is stable (InsertionSort); MergeSort is requested
# explicitly here because it is guaranteed stable.
country_city = [
    ("UK", "London"),
    ("US", "New York"),
    ("US", "Birmingham"),
    ("UK", "Birmingham"),
]

function show_rows(title, rows)
    println(title)
    for (country, city) in rows
        println(country, " ", city)
    end
end

city_sorted = sort(country_city, by = x -> x[2], alg = MergeSort)
country_sorted = sort(country_city, by = x -> x[1], alg = MergeSort)

show_rows("Original:", country_city)
println()
show_rows("When sorted by city:", city_sorted)
println()
show_rows("When sorted by country:", country_sorted)
