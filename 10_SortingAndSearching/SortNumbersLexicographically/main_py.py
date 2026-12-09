# Rosetta Code: Sort numbers lexicographically - https://rosettacode.org/wiki/Sort_numbers_lexicographically
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
def lex_order(n):
    if n < 1:
        return sorted(map(str, range(n, 2)))
    return sorted(map(str, range(1, n + 1)))

if __name__ == "__main__":
    print("In lexicographical order:\n")
    for n in [0, 5, 13, 21, -22]:
        print(f"{n:3}: [{', '.join(lex_order(n))}]")
