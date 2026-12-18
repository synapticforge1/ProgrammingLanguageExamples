# Rosetta Code: Read a file line by line - https://rosettacode.org/wiki/Read_a_file_line_by_line
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
import os
if __name__=="__main__":
    cwd = os.path.dirname(os.path.abspath(__file__))
    with open(cwd + "/rsc/input.txt", "r") as file:
        for line in file:
            print(line.strip())

