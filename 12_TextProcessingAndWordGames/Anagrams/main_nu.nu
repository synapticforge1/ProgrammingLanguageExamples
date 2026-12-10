# Rosetta Code: Anagrams - https://rosettacode.org/wiki/Anagrams
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
let groups = (
    open --raw rsc/unixdict.txt
    | lines
    | where {|w| $w != "" }
    | each {|w| { key: ($w | split chars | sort | str join), word: $w } }
    | group-by key --to-table      # keeps first-seen key order
    | each {|g| $g.items | get word }
)
let count = ($groups | each {|g| $g | length } | math max)
for g in ($groups | where {|g| ($g | length) >= $count }) {
    print ("[" + ($g | each {|w| "'" + $w + "'" } | str join ", ") + "]")
}
