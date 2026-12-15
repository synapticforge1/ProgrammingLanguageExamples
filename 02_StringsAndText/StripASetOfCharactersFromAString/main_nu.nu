# Rosetta Code: Strip a set of characters from a string - https://rosettacode.org/wiki/Strip_a_set_of_characters_from_a_string
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
def strip-chars [s: string, r: string] {
    let drop = ($r | split chars)
    $s | split chars | where {|c| $c not-in $drop } | str join
}

print (strip-chars "She was a soul stripper. She took my heart!" "aei")
