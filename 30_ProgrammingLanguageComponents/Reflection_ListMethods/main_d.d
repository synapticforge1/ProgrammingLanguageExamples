// Rosetta Code: Reflection/List methods - https://rosettacode.org/wiki/Reflection/List_methods
// Based on the Rosetta Code D solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Changed from the RC code: the names are sorted; the class's methods inherited from Object (toString, toHash, opCmp, opEquals, factory) are left out.
struct S {
    bool b;

    void foo() {}
    private void bar() {}
}

class C {
    bool b;

    void foo() {}
    private void bar() {}
}

void printMethods(T)() if (is(T == class) || is(T == struct)) {
    import std.stdio;
    import std.traits;
    import std.algorithm : sort;

    writeln("Methods of ", T.stringof, ":");
    string[] names;
    foreach (m; __traits(allMembers, T)) {
        static if (__traits(compiles, (typeof(__traits(getMember, T, m))))) {
            alias typeof(__traits(getMember, T, m)) ti;
            static if (isFunction!ti) {
                static if (!is(T == class) || !__traits(hasMember, Object, m))
                    names ~= m;
            }
        }
    }
    sort(names);
    foreach (m; names) writeln("    ", m);
}

void main() {
    printMethods!S;
    printMethods!C;
}
