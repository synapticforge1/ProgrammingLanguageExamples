# Rosetta Code: Secure temporary file - https://rosettacode.org/wiki/Secure_temporary_file
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# mktemp creates the file exclusively and returns its path
let path = (mktemp)
print $"Temporary file created exclusively - Exists: ($path | path exists)"
"Hello, temporary file" | save -f $path
print $"Wrote and read back: (open --raw $path)"
rm $path
print $"Cleanup Check - Exists: ($path | path exists)"
