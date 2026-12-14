# Rosetta Code: Loop over multiple arrays simultaneously - https://rosettacode.org/wiki/Loop_over_multiple_arrays_simultaneously
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
if __name__=="__main__":
    print ( '\n'.join(''.join(x) for x in zip('abc', 'ABC', '123')) )