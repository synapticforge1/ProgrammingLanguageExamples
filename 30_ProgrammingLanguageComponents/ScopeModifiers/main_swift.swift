// Rosetta Code: Scope modifiers - https://rosettacode.org/wiki/Scope_modifiers
// Transliterated from main_py.py (Rosetta Code has no Swift solution). Swift cannot name a global that a local hides, so scoped_global calls a top-level function. Task text: GFDL 1.3. See ATTRIBUTION.md.
let x = "From global scope"

func globalX() -> String { return x }

func outerfunc() {
    let x = "From scope at outerfunc"

    func scopedLocal() -> String {
        let x = "scope local"
        return "scoped_local scope gives x = " + x
    }
    print(scopedLocal())

    func scopedNonlocal() -> String { return "scoped_nonlocal scope gives x = " + x }
    print(scopedNonlocal())

    func scopedGlobal() -> String { return "scoped_global scope gives x = " + globalX() }
    print(scopedGlobal())

    func scopedNotdefinedlocally() -> String { return "scoped_notdefinedlocally scope gives x = " + x }
    print(scopedNotdefinedlocally())
}

outerfunc()
