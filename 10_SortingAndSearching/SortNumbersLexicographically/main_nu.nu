# Rosetta Code: Sort numbers lexicographically - https://rosettacode.org/wiki/Sort_numbers_lexicographically
# Transliterated from main_c.c (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
def lex-order [n: int] {
    let first = if $n < 1 { $n } else { 1 }
    let last = if $n < 1 { 1 } else { $n }
    $first..$last | each {|i| $i | into string } | sort | each {|s| $s | into int }
}

print "In lexicographical order:\n"
for n in [0 5 13 21 -22] {
    let body = (lex-order $n | each {|v| $v | into string } | str join ", ")
    let num = ($n | into string | fill --alignment right --width 3)
    print $"($num): [($body)]"
}
