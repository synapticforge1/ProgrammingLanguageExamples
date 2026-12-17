# Rosetta Code: List comprehensions - https://rosettacode.org/wiki/List_comprehensions
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
# Triples1 is the RC array comprehension; Triples2 is its generator form (collected); Triples3 filters all ordered candidates.
show_triples(label, ts) = println(label, ": [", join(["($x, $y, $z)" for (x, y, z) in ts], ", "), "]")

n = 20

show_triples("Triples1", [(x, y, z) for x = 1:n for y = x:n for z = y:n if x^2 + y^2 == z^2])

show_triples("Triples2", collect(((x, y, z) for x = 1:n for y = x:n for z = y:n if x^2 + y^2 == z^2)))

show_triples("Triples3", [(x, y, z) for x in 1:n for y in 1:n for z in 1:n if x^2 + y^2 == z^2 && x <= y <= z])
