// Rosetta Code: Respond to an unknown method call - https://rosettacode.org/wiki/Respond_to_an_unknown_method_call
// Adapted from the Rosetta Code C# solution (GFDL 1.3), updated for the shared test data (it keeps its DynamicObject, which handles any method name). See ATTRIBUTION.md.
using System;
using System.Dynamic;

class Example : DynamicObject
{
    public void foo() { Console.WriteLine("this is foo"); }
    public void bar() { Console.WriteLine("this is bar"); }

    // Called by the dynamic binder for any method this class does not define.
    public override bool TryInvokeMember(InvokeMemberBinder binder, object[] args, out object result)
    {
        result = null;

        Console.WriteLine("tried to handle unknown method {0}", binder.Name);
        if (args.Length != 0)
            Console.WriteLine("it had arguments: ('{0}'{1})", string.Join("', '", args), args.Length == 1 ? "," : "");
        return true;
    }
}

class Program
{
    static void Main(string[] args)
    {
        dynamic ex = new Example();

        ex.foo();
        ex.bar();
        ex.grill();
        ex.ding("dong");
    }
}
