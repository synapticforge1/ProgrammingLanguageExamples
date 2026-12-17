# Rosetta Code: Variadic function - https://rosettacode.org/wiki/Variadic_function
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
print_each(X...) = for x in X; println(x); end

print_each("Mary", "had", "a", "little", "lamb")
args = ["Rosetta", "Code", "Is", "Awesome!"]
print_each(args...)
