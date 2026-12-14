# Rosetta Code: Soundex - https://rosettacode.org/wiki/Soundex
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
def get_code(c):
    code_map = {
        'B': "1", 'F': "1", 'P': "1", 'V': "1",
        'C': "2", 'G': "2", 'J': "2", 'K': "2", 'Q': "2", 'S': "2", 'X': "2", 'Z': "2",
        'D': "3", 'T': "3",
        'L': "4",
        'M': "5", 'N': "5",
        'R': "6",
        'H': "-", 'W': "-"
    }
    return code_map.get(c, "")

def soundex(s):
    if not s:
        return ""
    result = [s[0].upper()]
    prev = get_code(result[0])
    count = 1
    for char in s[1:]:
        if count == 4:
            break
        curr = get_code(char.upper())
        if curr and curr != "-" and curr != prev:
            result.append(curr)
            count += 1
        if curr != "-":
            prev = curr
    return ''.join(result).ljust(4, '0')[:4]

def main():
    pairs = [
        ("Ashcraft", "A261"),
        ("Ashcroft", "A261"),
        ("Gauss", "G200"),
        ("Ghosh", "G200"),
        ("Hilbert", "H416"),
        ("Heilbronn", "H416"),
        ("Lee", "L000"),
        ("Lloyd", "L300"),
        ("Moses", "M220"),
        ("Pfister", "P236"),
        ("Robert", "R163"),
        ("Rupert", "R163"),
        ("Rubin", "R150"),
        ("Tymczak", "T522"),
        ("Soundex", "S532"),
        ("Example", "E251")
    ]
    for name, code in pairs:
        print(f"{name:<9} -> {code} -> {str(soundex(name) == code).lower()}")

if __name__ == "__main__":
    main()

