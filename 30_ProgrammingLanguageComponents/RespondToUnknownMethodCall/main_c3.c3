// Rosetta Code: Respond to an unknown method call - https://rosettacode.org/wiki/Respond_to_an_unknown_method_call
// Transliterated from main_py.py (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// C3 has no method-missing hook: an "object" is a table of names and functions, and call answers a name not in it.
import std::io;

alias Fn = fn void();

struct Method
{
    String name;
    Fn run;
}

fn void foo() { io::printn("this is foo"); }
fn void bar() { io::printn("this is bar"); }

Method[2] example = { { "foo", &foo }, { "bar", &bar } };

fn void call(String name, String[] args)
{
    foreach (m : example)
    {
        if (m.name == name)
        {
            m.run();
            return;
        }
    }
    io::printfn("tried to handle unknown method %s", name);
    if (args.len != 0)
    {
        io::print("it had arguments: (");
        foreach (i, a : args) io::printf("%s'%s'", i != 0 ? ", " : "", a);
        io::printfn("%s)", args.len == 1 ? "," : "");
    }
}

fn void main()
{
    call("foo", {});
    call("bar", {});
    call("grill", {});
    call("ding", { "dong" });
}
