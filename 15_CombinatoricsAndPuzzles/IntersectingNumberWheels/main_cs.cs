// Rosetta Code: Intersecting number wheels - https://rosettacode.org/wiki/Intersecting_number_wheels
// Based on the Rosetta Code C# solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
using System;
using System.Collections.Generic;
using System.Linq;

public static class IntersectingNumberWheels
{
    public static void Main() {
        Show("A: 1 2 3", TurnWheels(('A', "123")));
        Show("A: 1 B 2; B: 3 4", TurnWheels(('A', "1B2"), ('B', "34")));
        Show("A: 1 D D; D: 6 7 8", TurnWheels(('A', "1DD"), ('D', "678")));
        Show("A: 1 B C; B: 3 4; C: 5 B", TurnWheels(('A', "1BC"), ('B', "34"), ('C', "5B")));
    }

    static IEnumerable<char> TurnWheels(params (char name, string values)[] wheels) {
        var data = wheels.ToDictionary(wheel => wheel.name, wheel => wheel.values.Loop().GetEnumerator());
        var primary = data[wheels[0].name];
        while (true) {
            yield return Turn(primary);
        }

        char Turn(IEnumerator<char> sequence) {
            sequence.MoveNext();
            char c = sequence.Current;
            return char.IsDigit(c) ? c : Turn(data[c]);
        }
    }

    static IEnumerable<T> Loop<T>(this IEnumerable<T> seq) {
        while (true) {
            foreach (T element in seq) yield return element;
        }
    }

    static void Show(string group, IEnumerable<char> sequence) {
        Console.WriteLine("Intersecting Number Wheel group:\n  " + group);
        Console.WriteLine("  Generates:\n    " + string.Join(" ", sequence.Take(20)) + " ...\n");
    }
}
