# Rosetta Code: Sort using a custom comparator - https://rosettacode.org/wiki/Sort_using_a_custom_comparator
# Transliterated from main_c.c (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
let strings = ["Here" "are" "some" "sample" "strings" "to" "be" "sorted"]

# descending length, then ascending case-insensitive order
let sorted = ($strings | sort-by {|s| [(0 - ($s | str length)) ($s | str downcase)] })
print ($sorted | str join " ")
