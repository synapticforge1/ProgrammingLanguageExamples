# Rosetta Code: Read a specific line from a file - https://rosettacode.org/wiki/Read_a_specific_line_from_a_file
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
# The following code reads the whole file into memory
# and so should not be used for large files
# which should instead be read line by line until the
# desired line is reached
import os
def main():
    try:
        cwd = os.path.dirname(os.path.abspath(__file__))
        with open(cwd + "/rsc/input.txt", "r") as file:
            lines = file.readlines()
        
        if len(lines) < 7:
            print(f"There are only {len(lines)} lines in the file")
        else:
            line7 = lines[6].strip()
            if not line7:
                print("The seventh line is empty")
            else:
                print(f"The seventh line is : {line7}")
    except FileNotFoundError:
        print("File 'input.txt' not found.")
    except IOError:
        print("An error occurred while reading the file.")

if __name__ == "__main__":
    main()

