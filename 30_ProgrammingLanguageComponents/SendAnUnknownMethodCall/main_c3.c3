// Rosetta Code: Send an unknown method call - https://rosettacode.org/wiki/Send_an_unknown_method_call
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// C3 has no run-time method lookup by name: the methods are listed in a name table, and looked up by the run-time name.
import std::io;

struct Example { int unused; }

fn int Example.foo(&self, int x) { return 42 + x; }

alias MethodFn = fn int(Example*, int);
struct Method { String name; MethodFn func; }

fn void main()
{
    Example example;
    Method[] methods = { { "foo", &Example.foo } };
    String name = "foo";
    foreach (m : methods)
    {
        if (m.name == name) io::printfn("%d", m.func(&example, 5));
    }
}
