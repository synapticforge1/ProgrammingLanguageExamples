# Rosetta Code: Sort using a custom comparator - https://rosettacode.org/wiki/Sort_using_a_custom_comparator
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
wl = filter(!isempty, split("""Here are some sample strings to be sorted""", r"\W+"))

sort!(wl; by=x -> (-length(x), lowercase(x)))
println(join(wl, " "))
