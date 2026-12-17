# Rosetta Code: Stack traces - https://rosettacode.org/wiki/Stack_traces
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Nu has no way to read its own call stack, so by D73 each command takes the list of its callers as a parameter, adds its own name, and inner prints the list, innermost first. Task text: GFDL 1.3. See ATTRIBUTION.md.

def inner [stack: list<string>] {
    let stack = ($stack | append "inner")
    $stack | reverse | each {|name| print $"at ($name)" } | ignore
}

def middle [stack: list<string>] {
    inner ($stack | append "middle")
}

def outer [stack: list<string>] {
    middle ($stack | append "outer")
}

outer ["main_nu.nu"]
