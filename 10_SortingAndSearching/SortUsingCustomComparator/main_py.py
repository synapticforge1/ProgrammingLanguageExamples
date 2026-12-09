# Rosetta Code: Sort using a custom comparator - https://rosettacode.org/wiki/Sort_using_a_custom_comparator
# Based on the Rosetta Code Python solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
strings = "Here are some sample strings to be sorted".split()

def mykey(x):
    return -len(x), x.upper()

print(" ".join(sorted(strings, key=mykey)))
