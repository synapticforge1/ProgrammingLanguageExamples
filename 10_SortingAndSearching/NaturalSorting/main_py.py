# Rosetta Code: Natural sorting - https://rosettacode.org/wiki/Natural_sorting
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
import re
import sys

# Set console output encoding to UTF-8
sys.stdout.reconfigure(encoding='utf-8')

r2 = re.compile(r'[ ]{2,}')
r3 = re.compile(r'\s')  # \s represents any whitespace character
r5 = re.compile(r'\d+')

# Only covers ISO-8859-1 accented characters plus (for consistency) Ÿ
uc_accented = ["ÀÁÂÃÄÅ", "Ç", "ÈÉÊË", "ÌÍÎÏ", "Ñ", "ÒÓÔÕÖØ", "ÙÚÛÜ", "ÝŸ"]
lc_accented = ["àáâãäå", "ç", "èéêë", "ìíîï", "ñ", "òóôõöø", "ùúûü", "ýÿ"]
uc_normal = "ACEINOUY"
lc_normal = "aceinouy"

# Only the commoner ligatures
uc_ligatures = "ÆĲŒ"
lc_ligatures = "æĳœ"
uc_separated = ["AE", "IJ", "OE"]
lc_separated = ["ae", "ij", "oe"]

# Miscellaneous replacements
misc_letters = "ßſʒ"
misc_replacements = ["ss", "s", "s"]

def to_display_string(s):
    """Displays strings including whitespace as if the latter were literal characters"""
    whitespace = ["\t", "\n", "\u000b", "\u000c", "\r"]
    whitespace2 = ["\\t", "\\n", "\\u000b", "\\u000c", "\\r"]
    for i in range(5):
        s = s.replace(whitespace[i], whitespace2[i])
    return s

def selector1(s):
    """Ignoring leading space(s)"""
    return s.lstrip(' ')

def selector2(s):
    """Ignoring multiple adjacent spaces i.e. condensing to a single space"""
    return r2.sub(' ', s)

def selector3(s):
    """Equivalent whitespace characters (equivalent to a space say)"""
    return r3.sub(' ', s)

def selector4(s):
    """Case independent sort"""
    return s.lower()

def selector5(s):
    """Numeric fields as numerics (deals with up to 20 digits)"""
    return r5.sub(lambda m: m.group().zfill(20), s)

def selector6(s):
    """Title sort"""
    if s.lower().startswith("the "):
        return s[4:]
    if s.lower().startswith("an "):
        return s[3:]
    if s.lower().startswith("a "):
        return s[2:]
    return s

def selector7(s):
    """Equivalent accented characters (and case)"""
    result = []
    for c in s:
        found = False
        for i, ucs in enumerate(uc_accented):
            if c in ucs:
                result.append(uc_normal[i])
                found = True
                break
        if not found:
            for i, lcs in enumerate(lc_accented):
                if c in lcs:
                    result.append(lc_normal[i])
                    found = True
                    break
        if not found:
            result.append(c)
    return ''.join(result).lower()

def selector8(s):
    """Separated ligatures"""
    for i, c in enumerate(uc_ligatures):
        s = s.replace(c, uc_separated[i])
    for i, c in enumerate(lc_ligatures):
        s = s.replace(c, lc_separated[i])
    return s

def selector9(s):
    """Character replacements"""
    for i, c in enumerate(misc_letters):
        s = s.replace(c, misc_replacements[i])
    return s

def main():
    print("The 9 string lists, sorted 'naturally':\n")
    
    s1 = [
        "ignore leading spaces: 2-2",
        " ignore leading spaces: 2-1",
        "  ignore leading spaces: 2+0", 
        "   ignore leading spaces: 2+1"
    ]
    s1.sort(key=selector1)
    print('\n'.join(f"'{s}'" for s in s1))

    s2 = [
        "ignore m.a.s spaces: 2-2",
        "ignore m.a.s  spaces: 2-1",
        "ignore m.a.s   spaces: 2+0", 
        "ignore m.a.s    spaces: 2+1"
    ]
    print()
    s2.sort(key=selector2)
    print('\n'.join(f"'{s}'" for s in s2))
    
    s3 = [
        "Equiv. spaces: 3-3",
        "Equiv.\rspaces: 3-2",
        "Equiv.\u000cspaces: 3-1", 
        "Equiv.\u000bspaces: 3+0", 
        "Equiv.\nspaces: 3+1", 
        "Equiv.\tspaces: 3+2"
    ]
    print()
    s3.sort(key=selector3)
    print('\n'.join(f"'{to_display_string(s)}'" for s in s3))

    s4 = [
        "cASE INDEPENENT: 3-2",
        "caSE INDEPENENT: 3-1",
        "casE INDEPENENT: 3+0", 
        "case INDEPENENT: 3+1"
    ]
    print()
    s4.sort(key=selector4)
    print('\n'.join(f"'{s}'" for s in s4))

    s5 = [
        "foo100bar99baz0.txt",
        "foo100bar10baz0.txt",
        "foo1000bar99baz10.txt",
        "foo1000bar99baz9.txt"
    ]
    print()
    s5.sort(key=selector5)
    print('\n'.join(f"'{s}'" for s in s5))

    s6 = [
        "The Wind in the Willows",
        "The 40th step more",
        "The 39 steps",
        "Wanda"
    ] 
    print()
    s6.sort(key=selector6)
    print('\n'.join(f"'{s}'" for s in s6))

    s7 = [
        "Equiv. ý accents: 2-2",
        "Equiv. Ý accents: 2-1",
        "Equiv. y accents: 2+0",
        "Equiv. Y accents: 2+1"
    ]
    print()
    s7.sort(key=selector7)
    print('\n'.join(f"'{s}'" for s in s7))

    s8 = [
        "Ĳ ligatured ij",
        "no ligature"
    ]
    print()
    s8.sort(key=selector8)
    print('\n'.join(f"'{s}'" for s in s8))

    s9 = [
        "Start with an ʒ: 2-2",
        "Start with an ſ: 2-1",
        "Start with an ß: 2+0",
        "Start with an s: 2+1"
    ]
    print()
    s9.sort(key=selector9)
    print('\n'.join(f"'{s}'" for s in s9))

if __name__ == "__main__":
    main()

