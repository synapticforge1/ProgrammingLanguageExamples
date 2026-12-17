// Rosetta Code: List comprehensions - https://rosettacode.org/wiki/List_comprehensions
// Based on the Rosetta Code C# solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Triples1 is the RC LINQ query; Triples2 (explicit SelectMany) and Triples3 (filter a product) are added.
using System;
using System.Collections.Generic;
using System.Linq;

static void Show(string label, IEnumerable<(int a, int b, int c)> ts) =>
  Console.WriteLine(label + ": [" + string.Join(", ", ts.Select(t => $"({t.a}, {t.b}, {t.c})")) + "]");

var ts =
  from a in Enumerable.Range(1, 20)
  from b in Enumerable.Range(a, 21 - a)
  from c in Enumerable.Range(b, 21 - b)
  where a * a + b * b == c * c
  select (a, b, c);
Show("Triples1", ts);

Show("Triples2",
  Enumerable.Range(1, 20).SelectMany(a =>
  Enumerable.Range(a, 21 - a).SelectMany(b =>
  Enumerable.Range(b, 21 - b).Where(c => a * a + b * b == c * c).Select(c => (a, b, c)))));

Show("Triples3",
  Enumerable.Range(1, 20).SelectMany(a => Enumerable.Range(1, 20).SelectMany(b => Enumerable.Range(1, 20).Select(c => (a, b, c))))
    .Where(t => t.a * t.a + t.b * t.b == t.c * t.c && t.a <= t.b && t.b <= t.c));
