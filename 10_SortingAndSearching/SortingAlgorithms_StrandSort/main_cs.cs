// Rosetta Code: Sorting algorithms/Strand sort - https://rosettacode.org/wiki/Sorting_algorithms/Strand_sort
// Written for this collection from the task description (Rosetta Code has no C# solution; this version does not follow main_c.c). Task text: GFDL 1.3. See ATTRIBUTION.md.
using System.Collections.Generic;
// merge two sorted lists
static List<int> strandSortRange(List<int> x, List<int> y)
{
    var o = new List<int>();
    int i = 0, j = 0;
    while (i < x.Count && j < y.Count) o.Add(x[i] <= y[j] ? x[i++] : y[j++]);
    while (i < x.Count) o.Add(x[i++]);
    while (j < y.Count) o.Add(y[j++]);
    return o;
}

// repeatedly pull an ascending strand out of the input and merge it into the result
static void strandSort(int[] a)
{
    var rem = new List<int>(a);
    var res = new List<int>();
    while (rem.Count > 0)
    {
        var sub = new List<int> { rem[0] };
        var keep = new List<int>();
        for (int i = 1; i < rem.Count; i++)
        {
            if (rem[i] >= sub[sub.Count - 1]) sub.Add(rem[i]);
            else keep.Add(rem[i]);
        }
        rem = keep;
        res = strandSortRange(res, sub);
    }
    res.CopyTo(a);
}

int[] a = { 4, 65, 2, -31, 0, 99, 2, 83, 782, 1 };
System.Console.WriteLine(string.Join(" ", a));
strandSort(a);
System.Console.WriteLine(string.Join(" ", a));
