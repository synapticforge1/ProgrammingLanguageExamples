// Original benchmark from this collection (not a Rosetta Code task): JRMHybridSort
// Transliterated from main_py.py.
// Changed (D29): timings to stderr; shared minstd data and a sorted/sum check on stdout.
// The "NumPy engine" is replaced by: structure scan + hand-written base-256 LSD radix sort
// (dense non-negative range) or Array.Sort(int[]) (introsort) otherwise.
using System.Diagnostics;
using System.Globalization;
using System.Text;

static void BuiltinSort(int[] a) => Array.Sort(a);

static void RadixSort(int[] a, int mx)
{
    int n = a.Length;
    int[] src = a, dst = new int[n];
    for (int shift = 0; shift < 32 && (mx >> shift) > 0; shift += 8)
    {
        var cnt = new int[257];
        for (int i = 0; i < n; i++) cnt[((src[i] >> shift) & 255) + 1]++;
        for (int i = 0; i < 256; i++) cnt[i + 1] += cnt[i];
        for (int i = 0; i < n; i++) dst[cnt[(src[i] >> shift) & 255]++] = src[i];
        (src, dst) = (dst, src);
    }
    if (!ReferenceEquals(src, a)) Array.Copy(src, a, n);
}

static void EngineSort(int[] a)
{
    int n = a.Length;
    bool isSorted = true, isRev = true;
    int mn = a[0], mx = a[0];
    for (int i = 1; i < n; i++)
    {
        if (a[i] < a[i - 1]) isSorted = false;
        if (a[i] > a[i - 1]) isRev = false;
        if (a[i] < mn) mn = a[i];
        if (a[i] > mx) mx = a[i];
    }
    if (isSorted) return;
    if (isRev) { Array.Reverse(a); return; }
    if ((long)mx - mn < (long)n * 5 && mn >= 0) RadixSort(a, mx);
    else BuiltinSort(a);
}

static void HybridSort(int[] a)
{
    int n = a.Length;
    if (n < 10000) { BuiltinSort(a); return; }
    int f = a[0], m = a[n / 2], l = a[n - 1];
    bool structured = (f <= m && m <= l) || (f >= m && m >= l);
    if (structured) BuiltinSort(a);
    else EngineSort(a);
}

// Park-Miller "minstd": state starts at 1 for each size.
ulong seed = 0;
uint Minstd()
{
    seed = seed * 48271UL % 2147483647UL;
    return (uint)seed;
}

int[] MakeData(int scene, int size)
{
    var d = new int[size];
    seed = 1;
    for (int i = 0; i < size; i++)
    {
        d[i] = scene switch
        {
            0 => 1,
            1 => i,
            2 => (int)(Minstd() % (uint)(size + 1)),
            _ => size - i,
        };
    }
    return d;
}

int[] sizes = { 1000, 10000, 100000, 1000000 };
string[] scenes = { "ones", "ascending", "random", "descending" };
string[] names = { "Array_Sort_builtin", "RADIX_ENGINE", "CS_HYBRID" };
var inv = CultureInfo.InvariantCulture;
var head = new StringBuilder("Algorithm".PadRight(20));
foreach (var s in sizes) head.Append(' ').Append(s.ToString(inv).PadRight(10));
Console.Error.WriteLine(head);
for (int sc = 0; sc < 4; sc++)
{
    Console.Error.WriteLine($"\n--- Data: {scenes[sc]} ---");
    var first = new int[4][];                          // the first algorithm's result for each size
    var agree = new bool[] { true, true, true, true }; // every result so far sorted and equal to the first
    for (int al = 0; al < 3; al++)
    {
        var row = new StringBuilder(names[al].PadRight(20));
        for (int s = 0; s < 4; s++)
        {
            int n = sizes[s];
            var d = MakeData(sc, n);
            long sum = 0;
            foreach (var v in d) sum += v;
            long t0 = Stopwatch.GetTimestamp();
            if (al == 0) BuiltinSort(d);
            else if (al == 1) EngineSort(d);
            else HybridSort(d);
            long t1 = Stopwatch.GetTimestamp();
            long sum2 = 0;
            for (int i = 0; i < n; i++) { sum2 += d[i]; if (i > 0 && d[i] < d[i - 1]) agree[s] = false; }
            if (sum != sum2) agree[s] = false;
            if (al == 0) first[s] = d;
            else if (!d.AsSpan().SequenceEqual(first[s])) agree[s] = false;
            double secs = (double)(t1 - t0) / Stopwatch.Frequency;
            row.Append(secs.ToString("F4", inv).PadRight(11));
        }
        Console.Error.WriteLine(row);
    }
    for (int s = 0; s < 4; s++)
    {
        int n = sizes[s];
        if (!agree[s]) { Console.WriteLine($"MISMATCH in {scenes[sc]} {n}"); return 1; }
        long sum = 0;
        foreach (var v in first[s]) sum += v;
        Console.WriteLine($"{scenes[sc],-10} {n,7}: sorted, sum {sum}, min {first[s][0]}, max {first[s][n - 1]}");
    }
}
Console.WriteLine("All sorts agree.");
return 0;
