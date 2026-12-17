// Rosetta Code: Scope modifiers - https://rosettacode.org/wiki/Scope_modifiers
// Transliterated from main_py.py (Rosetta Code has no D solution). D forbids a nested function's local to shadow the enclosing one, so scoped_local is a module-level function; `.x` names the module-level variable. Task text: GFDL 1.3. See ATTRIBUTION.md.
import std.stdio;

string x = "From global scope";

string scopedLocal() {
    string x = "scope local";
    return "scoped_local scope gives x = " ~ x;
}

void outerfunc() {
    string x = "From scope at outerfunc";

    writeln(scopedLocal());

    string scopedNonlocal() { return "scoped_nonlocal scope gives x = " ~ x; }
    writeln(scopedNonlocal());

    string scopedGlobal() { return "scoped_global scope gives x = " ~ .x; }
    writeln(scopedGlobal());

    string scopedNotdefinedlocally() { return "scoped_notdefinedlocally scope gives x = " ~ x; }
    writeln(scopedNotdefinedlocally());
}

void main() {
    outerfunc();
}
