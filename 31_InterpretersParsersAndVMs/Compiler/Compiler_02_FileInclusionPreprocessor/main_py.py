# Rosetta Code: Compiler/Simple file inclusion pre processor - https://rosettacode.org/wiki/Compiler/Simple_file_inclusion_pre_processor
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Changed (D59): reads rsc/input.txt when no file is given.
import sys
import re

def includefile(s):
    try:
        m = re.search(r"(\s)include\(\"([^\"]+)\"\)(\s)", s)
        if m:
            with open(m.group(2), 'r') as file:
                return m.group(1) + file.read() + m.group(3)
    except Exception as y:
        print(f"Warning: {y}", file=sys.stderr)
        return s

infile = sys.argv[1] if len(sys.argv) > 1 else "rsc/input.txt"
outfile = sys.argv[2] if len(sys.argv) > 2 else sys.stdout

with open(infile, 'r') if isinstance(infile, str) else infile as input_file:
    input_text = input_file.read()

output = re.sub(r"\sinclude\(\"[^\"]+\"\)\s", lambda m: includefile(m.group(0)), input_text)

with open(outfile, 'w') if isinstance(outfile, str) else outfile as output_file:
    output_file.write(output)

