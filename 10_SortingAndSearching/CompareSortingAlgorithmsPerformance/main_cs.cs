// Rosetta Code: Compare sorting algorithms' performance - https://rosettacode.org/wiki/Compare_sorting_algorithms'_performance
// Transliterated from main_java.java (Rosetta Code has no C# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
using System.Diagnostics;

static void BubbleSort(int[] a)
{
    int n = a.Length;
    while (n != 0)
    {
        int n2 = 0;
        for (int i = 1; i < n; i++)
        {
            if (a[i - 1] > a[i])
            {
                (a[i], a[i - 1]) = (a[i - 1], a[i]);
                n2 = i;
            }
        }
        n = n2;
    }
}

static void InsertionSort(int[] a)
{
    for (int index = 1; index < a.Length; index++)
    {
        int value = a[index];
        int sub = index - 1;
        while (sub >= 0 && a[sub] > value)
        {
            a[sub + 1] = a[sub];
            sub--;
        }
        a[sub + 1] = value;
    }
}

static void QuickRec(int[] a, int first, int last)
{
    if (last - first < 1) return;
    int pivot = a[first + (last - first) / 2];
    int left = first, right = last;
    while (left <= right)
    {
        while (a[left] < pivot) left++;
        while (a[right] > pivot) right--;
        if (left <= right)
        {
            (a[left], a[right]) = (a[right], a[left]);
            left++;
            right--;
        }
    }
    if (first < right) QuickRec(a, first, right);
    if (left < last) QuickRec(a, left, last);
}

static void QuickSort(int[] a) => QuickRec(a, 0, a.Length - 1);

static void RadixSort(int[] a)
{
    int max = a.Max();
    for (int exponent = 1; max / exponent > 0; exponent *= 10)
    {
        var output = new int[a.Length];
        var count = new int[10];
        for (int i = 0; i < a.Length; i++) count[(a[i] / exponent) % 10]++;
        for (int i = 1; i <= 9; i++) count[i] += count[i - 1];
        for (int i = a.Length - 1; i >= 0; i--)
        {
            int t = (a[i] / exponent) % 10;
            output[count[t] - 1] = a[i];
            count[t]--;
        }
        Array.Copy(output, a, a.Length);
    }
}

static void ShellSort(int[] a)
{
    foreach (int gap in new[] { 701, 301, 132, 57, 23, 10, 4, 1 }) // Marcin Ciura's gap sequence
    {
        for (int i = gap; i < a.Length; i++)
        {
            int temp = a[i];
            int j = i;
            while (j >= gap && a[j - gap] > temp)
            {
                a[j] = a[j - gap];
                j -= gap;
            }
            a[j] = temp;
        }
    }
}

// Fixed-seed LCG so every language produces the same sequence
static int[] Random(int n)
{
    var r = new int[n];
    uint state = 12345;
    for (int i = 0; i < n; i++)
    {
        state = unchecked(state * 1103515245u + 12345u) & 0x7fffffffu;
        r[i] = 1 + (int)((state >> 8) % (uint)(10 * n));
    }
    return r;
}

var sorts = new (string, Action<int[]>)[]
{
    ("Bubble", BubbleSort), ("Insert", InsertionSort), ("Quick", QuickSort), ("Radix", RadixSort), ("Shell", ShellSort),
};
var sequences = new (string, Func<int, int[]>)[]
{
    ("All Ones", n => Enumerable.Repeat(1, n).ToArray()),
    ("Ascending", n => Enumerable.Range(1, n).ToArray()),
    ("Random", Random),
};

foreach (int n in new[] { 1, 10, 100, 300 })
{
    foreach (var (seqTitle, make) in sequences)
    {
        foreach (var (sortTitle, sort) in sorts)
        {
            var a = make(n);
            var sw = Stopwatch.StartNew();
            sort(a);
            sw.Stop();
            bool ok = true;
            long sum = 0;
            for (int i = 0; i < a.Length; i++)
            {
                if (i > 0 && a[i - 1] > a[i]) ok = false;
                sum += a[i];
            }
            Console.WriteLine($"{seqTitle} {sortTitle} n={n} sorted={(ok ? "true" : "false")} sum={sum}");
            Console.Error.WriteLine($"time {seqTitle} {sortTitle} n={n}: {sw.ElapsedTicks * 1000000 / Stopwatch.Frequency} us");
        }
    }
}
