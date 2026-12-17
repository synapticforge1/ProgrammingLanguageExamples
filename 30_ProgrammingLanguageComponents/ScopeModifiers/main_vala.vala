// Rosetta Code: Scope modifiers - https://rosettacode.org/wiki/Scope_modifiers
// Transliterated from main_py.py (Rosetta Code has no Vala solution). Vala puts the global x in a class as a constant (Scopes.x; a static field is still null here); local functions are nested methods (experimental), and a local may not shadow an enclosing local, so scoped_local uses local_x. Task text: GFDL 1.3. See ATTRIBUTION.md.
class Scopes {
    public const string x = "From global scope";

    public static void outerfunc() {
        string x = "From scope at outerfunc";

        string scoped_local() {
            string local_x = "scope local"; // Vala rejects a local that shadows an enclosing local
            return "scoped_local scope gives x = " + local_x;
        }
        print("%s\n", scoped_local());

        string scoped_nonlocal() {
            return "scoped_nonlocal scope gives x = " + x;
        }
        print("%s\n", scoped_nonlocal());

        string scoped_global() {
            return "scoped_global scope gives x = " + Scopes.x;
        }
        print("%s\n", scoped_global());

        string scoped_notdefinedlocally() {
            return "scoped_notdefinedlocally scope gives x = " + x;
        }
        print("%s\n", scoped_notdefinedlocally());
    }
}

void main() {
    Scopes.outerfunc();
}
