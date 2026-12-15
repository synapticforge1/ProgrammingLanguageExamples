# Rosetta Code: Strip comments from a string - https://rosettacode.org/wiki/Strip_comments_from_a_string
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
def remove-comments [line: string, sep: string] {
    mut result = $line
    for s in ($sep | split chars) {
        let i = ($result | str index-of $s)
        if $i >= 0 {
            $result = ($result | str substring 0..<$i)
        }
    }
    $result | str trim
}

print (remove-comments "apples ; pears # and bananas" ";#")
print (remove-comments "apples ; pears # and bananas" "!")
