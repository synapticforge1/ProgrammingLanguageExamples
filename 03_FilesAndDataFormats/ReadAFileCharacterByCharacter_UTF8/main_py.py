# Rosetta Code: Read a file character by character/UTF8 - https://rosettacode.org/wiki/Read_a_file_character_by_character/UTF8
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Changed: stdout is switched to UTF-8 (the Windows default code page cannot print every character).
import io, os, sys

def main():
    sys.stdout.reconfigure(encoding="utf-8")
    cwd = os.path.dirname(os.path.abspath(__file__))
    path = cwd + "/rsc/input.txt"
    
    try:
        with io.open(path, mode="r", encoding="utf-8") as reader:
            while True:
                char = reader.read(1)
                if not char:
                    break
                print(char)
    except IOError as ioe:
        print(f"An error occurred: {ioe}")

if __name__ == "__main__":
    main()

