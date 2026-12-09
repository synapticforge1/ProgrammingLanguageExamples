// Rosetta Code: Sort three variables - https://rosettacode.org/wiki/Sort_three_variables
// Based on the Rosetta Code C# solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
using System;
public class Program
{
    public static void Main()
    {
        var (a, b, c) = (
            "lions, tigers, and",
            "bears, oh my!",
            "(from the \"Wizard of OZ\")");
        Console.WriteLine($"Before: x = {a}; y = {b}; z = {c}");

        //Sort with generic method:
        Sort(ref a, ref b, ref c);
        Console.WriteLine($"After:  x = {a}; y = {b}; z = {c}");

        (int x, int y, int z) = (77444, -12, 0);
        Console.WriteLine($"Before: x = {x}; y = {y}; z = {z}");

        //Sort directly:
        if (x > y) (x, y) = (y, x);
        if (x > z) (x, z) = (z, x);
        if (y > z) (y, z) = (z, y);
        Console.WriteLine($"After:  x = {x}; y = {y}; z = {z}");
    }

    public static void Sort<T>(ref T a, ref T b, ref T c)
        where T : IComparable<T>
    {
        if (a.CompareTo(b) > 0) (a, b) = (b, a);
        if (a.CompareTo(c) > 0) (a, c) = (c, a);
        if (b.CompareTo(c) > 0) (b, c) = (c, b);
    }
}
