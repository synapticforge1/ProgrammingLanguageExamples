# Rosetta Code: Read entire file - https://rosettacode.org/wiki/Read_entire_file
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
import os

def main():
    cwd = os.path.dirname(os.path.abspath(__file__))
    with open(cwd + "/rsc/input.txt", "r", encoding="utf-8") as file:
        print(file.read())

if __name__ == "__main__":
    main()

