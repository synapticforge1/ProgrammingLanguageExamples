# Rosetta Code: Reflection/Get source - https://rosettacode.org/wiki/Reflection/Get_source
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Nu reflection: `view source` prints the source text of a custom command.
def some-func [] {
    print "some-func called"
}

print "Function : some-func"
print "Source   :"
print (view source some-func)
