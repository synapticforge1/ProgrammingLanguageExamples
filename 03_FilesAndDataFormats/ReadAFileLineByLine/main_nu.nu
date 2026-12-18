# Rosetta Code: Read a file line by line - https://rosettacode.org/wiki/Read_a_file_line_by_line
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
for line in (open --raw rsc/input.txt | lines) {
    print ($line | str trim)
}
