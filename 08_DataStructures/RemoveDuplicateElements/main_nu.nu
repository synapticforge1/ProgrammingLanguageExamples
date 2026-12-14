# Rosetta Code: Remove duplicate elements - https://rosettacode.org/wiki/Remove_duplicate_elements
# Based on the Rosetta Code Nu solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
[1 2 3 a b c 2 3 4 b c d] | uniq | each {|x| if ($x | describe) == "string" { $"'($x)'" } else { $"($x)" } } | str join ", " | $"[($in)]" | print
