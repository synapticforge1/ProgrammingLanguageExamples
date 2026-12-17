# Rosetta Code: Call a function - https://rosettacode.org/wiki/Call_a_function
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Nu commands are called with positional arguments, optional positionals (?), flags (named arguments) and a rest
# parameter (...v) for a variable number of arguments.
def fun1 [] { print "No arguments" }

def fun2 [i: int] { print $"One argument = ($i)" }

def fun3 [i: int, --j: int = 0] {
    print $"One required argument = ($i), one optional argument = ($j)"
}

def fun4 [...v: int] { print $"Variable number of arguments = ($v | to nuon)" }

def fun5 [i: int] { $i * $i }

def fun6 [i: int, f: closure] { do $f $i }

def fun7 [i: int] { $i / 2.0 }

def fun8 [x: string] { {|y| $x + " " + $y } }

fun1                      # no arguments
fun2 2                    # fixed number of arguments, one here
fun3 3                    # optional argument, default value used here
fun4 4 5 6                # variable number of arguments
fun3 --j 8 7              # named arguments, order unimportant
let b = false
if $b { fun1 } else { fun2 9 }                       # statement context
print (1 + (fun6 4 {|x| fun5 $x }) + 3)             # first class context within an expression
print (fun5 5)                                        # obtaining return value
print (2.6 | math round)                              # built-in command
fun1                      # subroutine (prints, returns nothing)
print (fun7 11)
let f = (fun8 "Hello")
print (do $f "world")                                # partial application by closure
