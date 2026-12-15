# Rosetta Code: String matching - https://rosettacode.org/wiki/String_matching
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
if __name__ == "__main__":
    s1 = "abracadabra"
    s2 = "abra"
    print(f"{s1} begins with {s2}: {s1.startswith(s2)}")
    print(f"{s1} ends with {s2}: {s1.endswith(s2)}")
    if s2 in s1:
        print(f"{s1} contains {s2} at these indices: ", end="")
        print(", ".join(str(i) for i in range(len(s1)) if s1.startswith(s2, i)))
    else:
        print(f"{s1} does not contain {s2}.")