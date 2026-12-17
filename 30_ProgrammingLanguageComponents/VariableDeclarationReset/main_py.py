# Rosetta Code: Variable declaration reset - https://rosettacode.org/wiki/Variable_declaration_reset
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
if __name__=="__main__":
    s = [1, 2, 2, 3, 4, 4, 5]
    
    for i in range(len(s)):
        curr = s[i]
        if i > 0 and curr == prev:
            print(i)
        prev = curr
