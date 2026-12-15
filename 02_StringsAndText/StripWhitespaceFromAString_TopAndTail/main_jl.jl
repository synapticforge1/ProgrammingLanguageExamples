# Rosetta Code: Strip whitespace from a string/Top and tail - https://rosettacode.org/wiki/Strip_whitespace_from_a_string/Top_and_tail
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
show_escaped(s) = println("'", escape_string(s), "'")

s = " \t \r \n String with spaces  \t  \r  \n  "
show_escaped(s)
show_escaped(lstrip(s))
show_escaped(rstrip(s))
show_escaped(strip(s))
