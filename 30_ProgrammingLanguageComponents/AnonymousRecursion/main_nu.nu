# Rosetta Code: Anonymous recursion - https://rosettacode.org/wiki/Anonymous_recursion
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md. Nu closures cannot call themselves, so the nested helper is a custom command defined inside the script's own def.
def fib [n: int] {
    def actual-fib [n: int] {
        if $n < 2 { $n } else { (actual-fib ($n - 1)) + (actual-fib ($n - 2)) }
    }
    if $n < 0 { null } else { actual-fib $n }
}

for n in [-1 0 1 2 3 4 5 10] {
    let r = (fib $n)
    if $r == null {
        print ("Fib(" + ($n | into string) + ") = None")
    } else {
        print ("Fib(" + ($n | into string) + ") = " + ($r | into string))
    }
}
