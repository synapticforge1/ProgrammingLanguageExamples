// Rosetta Code: Time a function - https://rosettacode.org/wiki/Time_a_function
// Transliterated from main_py.py (Rosetta Code has no C# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.Linq;

const int Reps = 10000;
long sink = 0;

static void Nothing() { }

static int Identity(int x) { return x; }

static List<int> Qsort(List<int> l)
{
    if (l.Count <= 1) return l;
    var lt = l.Skip(1).Where(y => y < l[0]).ToList();
    var ge = l.Skip(1).Where(y => y >= l[0]).ToList();
    var result = Qsort(lt);
    result.Add(l[0]);
    result.AddRange(Qsort(ge));
    return result;
}

static string Show(List<int> v) { return "[" + string.Join(", ", v) + "]"; }

// microseconds per call of f, measured with a Stopwatch
static double Usec(Action f)
{
    long start = Stopwatch.GetTimestamp();
    for (int i = 0; i < Reps; i++) f();
    return Stopwatch.GetElapsedTime(start).TotalMilliseconds * 1000.0 / Reps;
}

void Report(string label, Action f)
{
    Console.Error.WriteLine($"{label} takes {Usec(f):F4} microseconds per call");
}

Console.WriteLine("nothing() -> none");
Report("nothing()", () => Nothing());
Console.WriteLine($"identity(1) -> {Identity(1)}");
Report("identity(1)", () => sink += Identity(1));
Console.WriteLine($"pow(2, 30) -> {(long)Math.Pow(2, 30)}");
Report("pow(2, 30)", () => sink += (long)Math.Pow(2, 30));
for (int n = 0; n < 10; n++)
{
    int len = n;
    Console.WriteLine($"qsort(range({n})) -> {Show(Qsort(Enumerable.Range(0, n).ToList()))}");
    Report($"qsort(range({n}))", () => sink += Qsort(Enumerable.Range(0, len).ToList()).Count);
}
