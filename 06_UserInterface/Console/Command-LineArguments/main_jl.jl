# Rosetta Code: Command-line arguments - https://rosettacode.org/wiki/Command-line_arguments
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
for (i, s) in enumerate(ARGS)
    println("argument #", i - 1, " is ", s)
end
