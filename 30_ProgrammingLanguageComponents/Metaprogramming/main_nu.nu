# Rosetta Code: Metaprogramming - https://rosettacode.org/wiki/Metaprogramming
# Transliterated from main_kt.kt (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Nu has no macros and no eval of strings. Its metaprogramming is code as data: closures are values, `view source`
# prints a command's own source, and `scope commands` lists the commands in scope, including the ones defined here.
def pwr [exp: float] { $in ** $exp }
def "double" [] { $in * 2 }

print (2.0 | pwr 8.0)
print (view source pwr)

# a command factory: builds a closure from a parameter, as a macro would build code
def make-multiplier [n: int] { {|x| $x * $n } }
let triple = (make-multiplier 3)
print (do $triple 14)
print (scope commands | where name in [pwr double make-multiplier] | get name | sort)
