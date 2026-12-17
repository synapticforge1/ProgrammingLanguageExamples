// Rosetta Code: Reflection/List methods - https://rosettacode.org/wiki/Reflection/List_methods
// Based on the Rosetta Code C# solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Changed from the RC code: the methods are sorted by name; object's inherited methods stay out (DeclaredOnly).
using System;
using System.Linq;
using System.Reflection;

public class Rosetta
{
    public static void Main()
    {
        //Let's get all methods, not just public ones.
        BindingFlags flags = BindingFlags.Instance | BindingFlags.Static
            | BindingFlags.Public | BindingFlags.NonPublic
            | BindingFlags.DeclaredOnly;

        foreach (var method in typeof(TestForMethodReflection).GetMethods(flags).OrderBy(m => m.Name, StringComparer.Ordinal))
            Console.WriteLine(method);
    }

    class TestForMethodReflection
    {
        public void MyPublicMethod() {}
        private void MyPrivateMethod() {}

        public static void MyPublicStaticMethod() {}
        private static void MyPrivateStaticMethod() {}
    }

}
