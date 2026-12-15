# Rosetta Code: Strip a set of characters from a string - https://rosettacode.org/wiki/Strip_a_set_of_characters_from_a_string
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
def strip_chars(s: str, r: str) -> str:
    return ''.join(char for char in s if char not in r)

if __name__ == "__main__":
    print(strip_chars("She was a soul stripper. She took my heart!", "aei"))
