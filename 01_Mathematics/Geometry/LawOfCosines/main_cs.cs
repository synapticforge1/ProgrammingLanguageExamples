// Rosetta Code: Law of cosines - triples - https://rosettacode.org/wiki/Law_of_cosines_-_triples
// Based on the Rosetta Code C# solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// RC's FindTriples (coefficient from -2 cos(angle), c from Math.Sqrt) is kept; the triples are now sorted and printed
// as main_py.py prints them, and the extra credit prints only its count.
using System;
using System.Collections.Generic;
using System.Linq;
using static System.Linq.Enumerable;

Console.OutputEncoding = new System.Text.UTF8Encoding(false);
LawOfCosinesTriples.Run();

public static class LawOfCosinesTriples
{
    public static void Run() {
        Console.WriteLine("Integer triangular triples for sides 1..13:");
        foreach (int degrees in new[] { 90, 60, 120 }) {
            var triples = FindTriples(degrees, 13)
                .Select(t => new[] { t.a, t.b, t.c }.OrderBy(x => x).ToArray())
                .OrderBy(t => t[0]).ThenBy(t => t[1]).ThenBy(t => t[2])
                .ToList();
            Console.WriteLine($"  {degrees,3} degrees has {triples.Count} solutions:");
            Console.WriteLine("    [" + string.Join(", ", triples.Select(t => $"({t[0]}, {t[1]}, {t[2]})")) + "]");
        }
        int count = FindTriples(60, 10_000).Count(NotAllTheSameLength);
        Console.WriteLine($"Extra credit: {count}");
    }

    private static IEnumerable<(int a, int b, int c)> FindTriples(int degrees, int maxSideLength) {
        double radians = degrees * Math.PI / 180;
        int coefficient = (int)Math.Round(Math.Cos(radians) * -2, MidpointRounding.AwayFromZero);
        int maxSideLengthSquared = maxSideLength * maxSideLength;
        return
            from a in Range(1, maxSideLength)
            from b in Range(1, a)
            let cc = a * a + b * b + a * b * coefficient
            where cc <= maxSideLengthSquared
            let c = (int)Math.Sqrt(cc)
            where c * c == cc
            select (a, b, c);
    }

    private static bool NotAllTheSameLength((int a, int b, int c) triple) => triple.a != triple.b || triple.a != triple.c;
}
