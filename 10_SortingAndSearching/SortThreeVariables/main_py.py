# Rosetta Code: Sort three variables - https://rosettacode.org/wiki/Sort_three_variables
# Based on the Rosetta Code Python solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
for x, y, z in [('lions, tigers, and', 'bears, oh my!', '(from the "Wizard of OZ")'), (77444, -12, 0)]:
    print(f'Before: x = {x}; y = {y}; z = {z}')
    x, y, z = sorted((x, y, z))
    print(f'After:  x = {x}; y = {y}; z = {z}')
