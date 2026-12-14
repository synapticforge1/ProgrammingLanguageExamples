# Rosetta Code: Associative array/Creation - https://rosettacode.org/wiki/Associative_array/Creation
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# A Nu record is an associative array that keeps insertion order.
mut olympic_medals = {}
$olympic_medals = ($olympic_medals | insert "United States" {gold: 1072, silver: 859, bronze: 749})
$olympic_medals = ($olympic_medals | insert "Soviet Union" {gold: 473, silver: 376, bronze: 355})
$olympic_medals = ($olympic_medals | insert "Great Britain" {gold: 246, silver: 276, bronze: 284})
$olympic_medals = ($olympic_medals | insert "Germany" {gold: 252, silver: 260, bronze: 270})

for entry in ($olympic_medals | transpose country medals) {
    let m = $entry.medals
    print $"($entry.country): Triple\(gold=($m.gold), silver=($m.silver), bronze=($m.bronze)\)"
}
