# Rosetta Code: Undefined values - https://rosettacode.org/wiki/Undefined_values
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Nu has a null value, tested with "== null". Reading an unset variable is a compile error.
mut name: any = null
if $name == null { print "name is undefined at first check" }
$name = "Chocolate"
if $name == null { print "name is undefined at second check" }
$name = null
if $name == null { print "name is undefined at third check" }
$name = 42
if $name == null { print "name is undefined at fourth check" }
print "Done"
