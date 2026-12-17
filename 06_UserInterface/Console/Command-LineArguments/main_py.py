# Rosetta Code: Command-line arguments - https://rosettacode.org/wiki/Command-line_arguments
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
import sys

def main(args):
    for i in range(len(args)):
        print(f"argument #{i} is {args[i]}")

if __name__ == "__main__":
    main(sys.argv[1:])  # Skip the first argument which is the script name
