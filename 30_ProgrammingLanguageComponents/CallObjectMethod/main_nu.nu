# Rosetta Code: Call an object method - https://rosettacode.org/wiki/Call_an_object_method
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Nu has no classes: the "object" is a record holding closures; the "static method" is a plain command.
def static-method [s: string] { print $s }

let mc = {instance_method: {|s| print $s}}
do $mc.instance_method "Hello instance world!"
static-method "Hello static world!"
