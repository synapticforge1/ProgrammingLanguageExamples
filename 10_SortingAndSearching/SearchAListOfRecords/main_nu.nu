# Rosetta Code: Search a list of records - https://rosettacode.org/wiki/Search_a_list_of_records
# Transliterated from main_c.c (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
let cities = [
    {name: "Lagos", population: 21.0}, {name: "Cairo", population: 15.2},
    {name: "Kinshasa-Brazzaville", population: 11.3}, {name: "Greater Johannesburg", population: 7.55},
    {name: "Mogadishu", population: 5.85}, {name: "Khartoum-Omdurman", population: 4.98},
    {name: "Dar Es Salaam", population: 4.7}, {name: "Alexandria", population: 4.58},
    {name: "Abidjan", population: 4.4}, {name: "Casablanca", population: 3.98}
]
print ($cities | enumerate | where item.name == "Dar Es Salaam" | first | get index)
print ($cities | where population < 5 | first | get name)
print ($cities | where {|c| $c.name | str starts-with "A"} | first | get population)
