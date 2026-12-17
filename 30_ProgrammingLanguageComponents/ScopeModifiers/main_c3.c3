// Rosetta Code: Scope modifiers - https://rosettacode.org/wiki/Scope_modifiers
// Transliterated from main_c.c (Rosetta Code has no C3 solution). C3 has no nested functions or closures over locals, so the outer x is passed in. Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;

String x = "From global scope";

fn void scoped_local()
{
    String x = "scope local";   // shadows the global x
    io::printfn("scoped_local scope gives x = %s", x);
}

fn void scoped_nonlocal(String outer_x)
{
    io::printfn("scoped_nonlocal scope gives x = %s", outer_x);
}

fn void scoped_global()
{
    io::printfn("scoped_global scope gives x = %s", x);
}

fn void scoped_notdefinedlocally(String outer_x)
{
    io::printfn("scoped_notdefinedlocally scope gives x = %s", outer_x);
}

fn void outerfunc()
{
    String outer_x = "From scope at outerfunc";
    scoped_local();
    scoped_nonlocal(outer_x);
    scoped_global();
    scoped_notdefinedlocally(outer_x);
}

fn void main()
{
    outerfunc();
}
