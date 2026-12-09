// Rosetta Code: Stream merge - https://rosettacode.org/wiki/Stream_merge
// Transliterated from main_c.c (Rosetta Code has no C# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
using System;
using System.Collections.Generic;

// N-stream merge: keep one buffered item per stream in a priority queue.
var streams = new List<IEnumerator<string>>
{
    new[] { "ant", "cat", "emu", "hen" }.AsEnumerable().GetEnumerator(),
    new[] { "bee", "cat", "dog", "hen", "owl" }.AsEnumerable().GetEnumerator(),
    new[] { "ape", "bat", "dog", "fox", "yak" }.AsEnumerable().GetEnumerator(),
};

var heap = new PriorityQueue<(string Item, int Stream), (string, int)>(
    Comparer<(string, int)>.Create((x, y) =>
    {
        int c = string.CompareOrdinal(x.Item1, y.Item1);
        return c != 0 ? c : x.Item2.CompareTo(y.Item2);
    }));
for (int i = 0; i < streams.Count; i++)
    if (streams[i].MoveNext()) heap.Enqueue((streams[i].Current, i), (streams[i].Current, i));

while (heap.Count > 0)
{
    var (item, i) = heap.Dequeue();
    Console.WriteLine(item);
    if (streams[i].MoveNext()) heap.Enqueue((streams[i].Current, i), (streams[i].Current, i));
}

static class Ext
{
    public static IEnumerable<T> AsEnumerable<T>(this T[] a) { foreach (var x in a) yield return x; }
}
