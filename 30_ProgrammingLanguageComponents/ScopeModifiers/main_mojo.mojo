# Rosetta Code: Scope modifiers - https://rosettacode.org/wiki/Scope_modifiers
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Note: Mojo 1.2 has no `global` or `nonlocal` keyword and no module-level `var`. The "global" x is a read-only
# comptime constant, global_x, visible in every function (named apart from the local x, which would shadow it).
# The "nonlocal" and "not defined locally" cases are nested `capturing` defs that read the outer function's x.

comptime global_x = "From global scope"


def outerfunc():
    var x = "From scope at outerfunc"

    def scoped_local() -> String:
        var x = "scope local"
        return "scoped_local scope gives x = " + x

    print(scoped_local())

    def scoped_nonlocal() capturing -> String:
        # Python: nonlocal x. The capture refers to the enclosing function's x.
        return "scoped_nonlocal scope gives x = " + x

    print(scoped_nonlocal())

    def scoped_global() -> String:
        # Python: global x. Here the module-level comptime constant.
        return "scoped_global scope gives x = " + global_x

    print(scoped_global())

    def scoped_notdefinedlocally() capturing -> String:
        return "scoped_notdefinedlocally scope gives x = " + x

    print(scoped_notdefinedlocally())


def main():
    outerfunc()
