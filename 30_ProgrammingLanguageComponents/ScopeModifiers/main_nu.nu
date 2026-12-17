# Rosetta Code: Scope modifiers - https://rosettacode.org/wiki/Scope_modifiers
# Transliterated from main_py.py (Rosetta Code has no Nu solution). A Nu custom command sees only constants of its file, so the global x is a `const` and scoped_global is a command; closures capture the enclosing let. Task text: GFDL 1.3. See ATTRIBUTION.md.
const x = "From global scope"

def scoped-global [] {
    "scoped_global scope gives x = " + $x
}

def outerfunc [] {
    let x = "From scope at outerfunc"

    let scoped_local = {||
        let x = "scope local"
        "scoped_local scope gives x = " + $x
    }
    print (do $scoped_local)

    let scoped_nonlocal = {|| "scoped_nonlocal scope gives x = " + $x }
    print (do $scoped_nonlocal)

    print (scoped-global)

    let scoped_notdefinedlocally = {|| "scoped_notdefinedlocally scope gives x = " + $x }
    print (do $scoped_notdefinedlocally)
}

outerfunc
