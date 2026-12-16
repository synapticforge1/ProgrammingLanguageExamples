# Rosetta Code: Interactive programming (repl) - https://rosettacode.org/wiki/Interactive_programming_(repl)
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Interactive session (D54):
#    $ nu
#    > def f [a: string, b: string, sep: string] { $a + $sep + $sep + $b }
#    > f "Rosetta" "Code" ":"
#    Rosetta::Code
# This program runs the same definition and call as a file.

def f [a: string, b: string, sep: string] {
    $a + $sep + $sep + $b
}

print (f "Rosetta" "Code" ":")
