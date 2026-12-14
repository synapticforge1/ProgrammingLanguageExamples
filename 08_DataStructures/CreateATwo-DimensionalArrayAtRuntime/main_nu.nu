# Rosetta Code: Create a two-dimensional array at runtime - https://rosettacode.org/wiki/Create_a_two-dimensional_array_at_runtime
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
let dim = [4 5]  # rows, columns
let array = (0..<($dim | first) | each {|i|
    0..<($dim | last) | each {|j| 1 + $i + $j }
})

for row in $array {
    print $"[ ($row | str join ', ') ]"
}
