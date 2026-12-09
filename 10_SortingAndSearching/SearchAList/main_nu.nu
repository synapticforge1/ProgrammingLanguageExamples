# Rosetta Code: Search a list - https://rosettacode.org/wiki/Search_a_list
# Transliterated from main_c.c (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
let haystack = ["Zig", "Zag", "Wally", "Ronald", "Bush", "Krusty", "Charlie", "Bush", "Bozo"]
for needle in ["Washington", "Bush"] {
    let idx = ($haystack | enumerate | where item == $needle | get index | get 0? | default (-1))
    if $idx < 0 {
        print $"($needle) is not in haystack"
    } else {
        print $"($idx) ($needle)"
    }
}
