# Rosetta Code: Strip a set of characters from a string - https://rosettacode.org/wiki/Strip_a_set_of_characters_from_a_string
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
stripChar = (s, r) -> replace(s, Regex("[$r]") => "")

println(stripChar("She was a soul stripper. She took my heart!", "aei"))
