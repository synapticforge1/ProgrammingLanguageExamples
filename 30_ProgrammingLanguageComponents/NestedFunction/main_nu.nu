# Rosetta Code: Nested function - https://rosettacode.org/wiki/Nested_function
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Nu closures cannot modify outer mutable variables, so the inner function is a custom command that takes the
# counter and returns the item with the next counter value; the outer function threads the counter through.
def make-item [counter: int, separator: string, item: string] {
    { text: $"($counter)($separator)($item)\n", counter: ($counter + 1) }
}

def make-list [separator: string] {
    let a = (make-item 1 $separator "first")
    let b = (make-item $a.counter $separator "second")
    let c = (make-item $b.counter $separator "third")
    $a.text + $b.text + $c.text
}

print -n (make-list ". ")
