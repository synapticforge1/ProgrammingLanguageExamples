# Rosetta Code: Interactive programming (repl) - https://rosettacode.org/wiki/Interactive_programming_(repl)
# Transliterated from main_py.py (Rosetta Code has no Julia solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Interactive session (D54):
#    $ julia
#    julia> f(a, b, sep) = a * sep * sep * b
#    f (generic function with 1 method)
#    julia> f("Rosetta", "Code", ":")
#    "Rosetta::Code"
# This program runs the same definition and call as a file.

f(a, b, sep) = a * sep * sep * b

println(f("Rosetta", "Code", ":"))
