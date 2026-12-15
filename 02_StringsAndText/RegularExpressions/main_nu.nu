# Rosetta Code: Regular expressions - https://rosettacode.org/wiki/Regular_expressions
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
mut string = "This is a string"

if ($string =~ 'string$') {
    print "Ends with string."
}

$string = ($string | str replace ' a ' ' another ')
print $string
