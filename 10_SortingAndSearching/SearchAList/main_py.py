# Rosetta Code: Search a list - https://rosettacode.org/wiki/Search_a_list
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
def main():
    haystack = ["Zig", "Zag", "Wally", "Ronald", "Bush", "Krusty", "Charlie", "Bush", "Bozo"]
    
    for needle in ["Washington", "Bush"]:
        index = haystack.index(needle) if needle in haystack else -1
        if index == -1:
            print(f"{needle} is not in haystack")
        else:
            print(f"{index} {needle}")

if __name__ == "__main__":
    main()

