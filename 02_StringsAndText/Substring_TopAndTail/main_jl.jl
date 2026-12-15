# Rosetta Code: Substring/Top and tail - https://rosettacode.org/wiki/Substring/Top_and_tail
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
for s in ("knights", "socks", "brooms")
    println("['", s[2:end], "', '", s[1:end-1], "', '", s[2:end-1], "']")
end
