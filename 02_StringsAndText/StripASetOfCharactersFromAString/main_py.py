def strip_chars(s: str, r: str) -> str:
    return ''.join(char for char in s if char not in r)

if __name__ == "__main__":
    print(strip_chars("She was a soul stripper. She took my heart!", "aei"))