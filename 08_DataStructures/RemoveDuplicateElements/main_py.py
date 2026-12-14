# Rosetta Code: Remove duplicate elements - https://rosettacode.org/wiki/Remove_duplicate_elements
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
if __name__=="__main__":
    items = [1, 2, 3, 'a', 'b', 'c', 2, 3, 4, 'b', 'c', 'd']
    unique = []
    for x in items:
        if x not in unique:
            unique.append(x)
    print(unique)
