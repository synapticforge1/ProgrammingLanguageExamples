// Rosetta Code: Variadic function - https://rosettacode.org/wiki/Variadic_function
// Based on the Rosetta Code C# solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
using System;

static void PrintAll(params object[] varargs) {
    foreach (var i in varargs) {
        Console.WriteLine(i);
    }
}

PrintAll("Mary", "had", "a", "little", "lamb");
object[] list = { "Rosetta", "Code", "Is", "Awesome!" };
PrintAll(list);
