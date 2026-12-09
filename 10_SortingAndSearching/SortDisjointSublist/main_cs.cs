// Rosetta Code: Sort disjoint sublist - https://rosettacode.org/wiki/Sort_disjoint_sublist
// Based on the Rosetta Code C# solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
using System;
using System.Linq;
using System.Collections.Generic;

var list = new List<int>{ 7, 6, 5, 4, 3, 2, 1, 0 };
SortSublist(list, 6, 1, 7);
Console.WriteLine("[" + string.Join(", ", list) + "]");

static void SortSublist<T>(List<T> list, params int[] indices)
    where T : IComparable<T>
{
    var sublist = indices.OrderBy(i => i)
        .Zip(indices.Select(i => list[i]).OrderBy(v => v),
            (Index, Value) => new { Index, Value });

    foreach (var entry in sublist) {
        list[entry.Index] = entry.Value;
    }
}
