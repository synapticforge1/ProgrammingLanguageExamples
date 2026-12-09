# Rosetta Code: Sort an array of composite structures - https://rosettacode.org/wiki/Sort_an_array_of_composite_structures
# Based on the Rosetta Code Python solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
from operator import itemgetter
people = [('David', 'Manager'), ('Alice', 'Sales'), ('Joanna', 'Director'),
          ('Henry', 'Admin'), ('Tim', 'Sales'), ('Juan', 'Admin')]
people.sort(key=itemgetter(0))
for name, category in people:
    print(f"{name:<6} : {category}")
