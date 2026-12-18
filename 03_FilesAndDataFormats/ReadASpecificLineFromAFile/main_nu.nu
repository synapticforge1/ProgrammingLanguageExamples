# Rosetta Code: Read a specific line from a file - https://rosettacode.org/wiki/Read_a_specific_line_from_a_file
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
let path = "rsc/input.txt"
if not ($path | path exists) {
    print "File 'input.txt' not found."
} else {
    let lines = (open --raw $path | lines)
    if ($lines | length) < 7 {
        print $"There are only ($lines | length) lines in the file"
    } else {
        let line7 = ($lines | get 6 | str trim)
        if ($line7 | is-empty) {
            print "The seventh line is empty"
        } else {
            print $"The seventh line is : ($line7)"
        }
    }
}
