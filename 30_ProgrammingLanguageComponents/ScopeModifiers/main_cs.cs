// Rosetta Code: Scope modifiers - https://rosettacode.org/wiki/Scope_modifiers
// Based on the Rosetta Code C# solution (GFDL 1.3), with the Python task's four x lookups added; Scopes.x names the static field a local hides. See ATTRIBUTION.md.
using System;

//public //visible to anything.
//protected //visible to current class and to derived classes.
//internal //visible to anything inside the same assembly (.dll/.exe).
//protected internal //visible to anything inside the same assembly and also to derived classes outside the assembly.
//private //visible only to the current class.
//private protected //visible to current class and to derived classes inside the same assembly.

IntPrinter.Show();
Scopes.OuterFunc();

public interface IPrinter
{
    void Print();
}

public class IntPrinter : IPrinter
{
    void IPrinter.Print() { // explicit implementation: only visible through the interface
        _ = 123;
    }

    public static void Show() {
        IPrinter p = new IntPrinter();
        p.Print();
    }
}

public static class Scopes
{
    static string x = "From global scope";

    public static void OuterFunc() {
        string x = "From scope at outerfunc";

        static string ScopedLocal() {
            string x = "scope local";
            return "scoped_local scope gives x = " + x;
        }
        Console.WriteLine(ScopedLocal());

        string ScopedNonlocal() { return "scoped_nonlocal scope gives x = " + x; }
        Console.WriteLine(ScopedNonlocal());

        string ScopedGlobal() { return "scoped_global scope gives x = " + Scopes.x; }
        Console.WriteLine(ScopedGlobal());

        string ScopedNotdefinedlocally() { return "scoped_notdefinedlocally scope gives x = " + x; }
        Console.WriteLine(ScopedNotdefinedlocally());
    }
}
