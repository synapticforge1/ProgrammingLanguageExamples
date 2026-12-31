# Rosetta Code: Sum of squares - https://rosettacode.org/wiki/Sum_of_squares
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Changed (D5): added the empty vector (the task requires 0 for it) as a fourth line.
if __name__=="__main__":
    print(sum(x * x for x in [1, 2, 3, 4, 5]))
    # or
    print(sum(x ** 2 for x in [1, 2, 3, 4, 5]))
    # or
    print(sum(pow(x, 2) for x in [1, 2, 3, 4, 5]))
    # the task: a zero-length vector gives 0
    print(sum(x * x for x in []))
