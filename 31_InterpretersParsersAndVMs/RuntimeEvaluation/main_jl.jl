# Rosetta Code: Runtime evaluation - https://rosettacode.org/wiki/Runtime_evaluation
# Transliterated from main_py.py (the Rosetta Code Julia solution does not evaluate this expression). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Julia has a built-in eval; it works in global scope, so a and b are globals.
a, b = -5, 7
# Warning (security): eval runs any code in its text. Never give it text from outside, such as typed input, a file or a web page.
println(eval(Meta.parse("abs(a * b)")))
