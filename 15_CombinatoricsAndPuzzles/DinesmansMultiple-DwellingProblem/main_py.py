# Rosetta Code: Dinesman's multiple-dwelling problem - https://rosettacode.org/wiki/Dinesman's_multiple-dwelling_problem
# Based on the Rosetta Code Python solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
from itertools import permutations

names = ['Baker', 'Cooper', 'Fletcher', 'Miller', 'Smith']

for [b, c, f, m, s] in permutations(range(1, 6)):
    if all([
        5 != b,
        1 != c,
        1 != f,
        5 != f,
        c < m,
        1 < abs(s - f),
        1 < abs(c - f)
    ]):
        for name, floor in zip(names, [b, c, f, m, s]):
            print(name, floor)
        break
else:
    print('No solution found.')
