# Rosetta Code: Unix/ls - https://rosettacode.org/wiki/Unix/ls
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
for e in sort(readdir())  # current directory, byte order
    println(e)
end
