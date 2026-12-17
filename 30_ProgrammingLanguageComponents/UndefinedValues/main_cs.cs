// Rosetta Code: Undefined values - https://rosettacode.org/wiki/Undefined_values
// Based on the Rosetta Code C# solution (GFDL 1.3) (a nullable value, null means undefined), adapted to the shared test data. See ATTRIBUTION.md.
// C# forbids reading an unassigned local (error CS0165) and forbids "int i = null"; a nullable type holds null.
using System;

object? name = null;

void Check(string which)
{
    if (name == null)
        Console.WriteLine("name is undefined at " + which + " check");
}

Check("first");
name = "Chocolate";
Check("second");
name = null;
Check("third");
name = 42;
Check("fourth");
Console.WriteLine("Done");
