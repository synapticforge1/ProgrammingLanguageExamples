# Rosetta Code: Unicode strings - https://rosettacode.org/wiki/Unicode_strings
# Adapted from the Rosetta Code Julia solution (GFDL 1.3), reduced to the shared demonstration (last code point of abcdé): only its Unicode idiom remains, the page's discussion examples are left out. See ATTRIBUTION.md.
四十二 = "abcdé" # Unicode is allowed in identifiers
println(Int(last(四十二))) # a Julia Char is one code point
