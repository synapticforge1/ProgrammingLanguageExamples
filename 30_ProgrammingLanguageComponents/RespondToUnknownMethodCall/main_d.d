// Rosetta Code: Respond to an unknown method call - https://rosettacode.org/wiki/Respond_to_an_unknown_method_call
// Based on the Rosetta Code D solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import std.stdio;
import std.array : join;
import std.conv : to;

struct Catcher {
    void foo() { writeln("this is foo"); }

    void bar() { writeln("this is bar"); }

    // Any method name that is not defined above ends up here.
    void opDispatch(string name, ArgsTypes...)(ArgsTypes args) {
        writefln("tried to handle unknown method %s", name);
        if (ArgsTypes.length) {
            string[] parts;
            foreach (arg; args)
                parts ~= to!string(arg);
            writefln("it had arguments: ('%s'%s)", parts.join("', '"), ArgsTypes.length == 1 ? "," : "");
        }
    }
}

void main() {
    Catcher ca;
    ca.foo();
    ca.bar();
    ca.grill();
    ca.ding("dong");
}
