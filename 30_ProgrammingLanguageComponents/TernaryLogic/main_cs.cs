// Rosetta Code: Ternary logic - https://rosettacode.org/wiki/Ternary_logic
// Based on the Rosetta Code C# solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
using System;

/// <summary>
/// Extension methods on nullable bool.
/// </summary>
/// <remarks>
/// The operators !, &, | and ^ are predefined.
/// </remarks>
public static class NullableBoolExtension
{
    public static bool? Implies(this bool? left, bool? right)
    {
        return !left | right;
    }

    public static bool? IsEquivalentTo(this bool? left, bool? right)
    {
        return left.HasValue && right.HasValue ? left == right : default(bool?);
    }

    // The operand form pads TRUE to five columns, as the other languages print it.
    public static string Pad(this bool? value)
    {
        return value.HasValue ? (value.Value ? "TRUE " : "FALSE") : "MAYBE";
    }

    public static string Format(this bool? value)
    {
        return value.HasValue ? (value.Value ? "TRUE" : "FALSE") : "MAYBE";
    }
}

public class Program
{
    private static void Main()
    {
        var values = new[] { false, true, default(bool?) };

        Console.WriteLine();
        Console.WriteLine("Trit logical inverse, '~'");
        foreach (var left in values)
        {
            Console.WriteLine("  ~{0} = {1}", left.Pad(), (!left).Format());
        }

        Console.WriteLine();
        Console.WriteLine("Trit logical and, '&'");
        foreach (var left in values)
            foreach (var right in values)
                Console.WriteLine("  {0} & {1} = {2}", left.Pad(), right.Pad(), (left & right).Format());

        Console.WriteLine();
        Console.WriteLine("Trit logical or, '|'");
        foreach (var left in values)
            foreach (var right in values)
                Console.WriteLine("  {0} | {1} = {2}", left.Pad(), right.Pad(), (left | right).Format());

        Console.WriteLine();
        Console.WriteLine("Trit logical exclusive-or, '^'");
        foreach (var left in values)
            foreach (var right in values)
                Console.WriteLine("  {0} ^ {1} = {2}", left.Pad(), right.Pad(), (left ^ right).Format());
    }
}
