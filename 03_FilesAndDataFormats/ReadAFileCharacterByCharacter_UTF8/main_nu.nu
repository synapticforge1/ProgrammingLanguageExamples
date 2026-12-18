# Rosetta Code: Read a file character by character/UTF8 - https://rosettacode.org/wiki/Read_a_file_character_by_character/UTF8
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# One UTF-8 character at a time (split chars).
try {
    open --raw rsc/input.txt | split chars | each {|c| print $c } | ignore
} catch {|e|
    print $"An error occurred: ($e.msg)"
}
