// Rosetta Code: Sorting algorithms/Sleep sort - https://rosettacode.org/wiki/Sorting_algorithms/Sleep_sort
// Transliterated from main_c.c (Rosetta Code has no C# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
using System.Collections.Generic;
using System.Linq;
using System.Threading;
// One thread per value: sleep value*50 ms, then append the value to the result.
static void sleepSort(int[] a)
{
    var result = new List<int>();
    var threads = a.Select(v => new Thread(() =>
    {
        Thread.Sleep(v * 50);
        lock (result) result.Add(v);
    })).ToList();
    foreach (var t in threads) t.Start();
    foreach (var t in threads) t.Join();
    result.CopyTo(a);
}

int[] a = { 3, 1, 4, 1, 5, 9, 2, 6 };
System.Console.WriteLine(string.Join(" ", a));
sleepSort(a);
System.Console.WriteLine(string.Join(" ", a));
