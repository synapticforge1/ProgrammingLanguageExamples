// Rosetta Code: Binary search - https://rosettacode.org/wiki/Binary_search
// Transliterated from main_c.c (Rosetta Code has no C# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
static int Bsearch(int[] a, int x)
{
    int i = 0, j = a.Length - 1;
    while (i <= j)
    {
        int k = i + ((j - i) / 2);
        if (a[k] == x) return k;
        else if (a[k] < x) i = k + 1;
        else j = k - 1;
    }
    return -1;
}

static int BsearchR(int[] a, int x, int i, int j)
{
    if (j < i) return -1;
    int k = i + ((j - i) / 2);
    if (a[k] == x) return k;
    else if (a[k] < x) return BsearchR(a, x, k + 1, j);
    else return BsearchR(a, x, i, k - 1);
}

static void Report(int x, int i) =>
    Console.WriteLine(i >= 0 ? $"{x} is at index {i}." : $"{x} is not found.");

int[] a = { -31, 0, 1, 2, 2, 4, 65, 83, 99, 782 };
Report(2, Bsearch(a, 2));
Report(782, Bsearch(a, 782));
Report(5, BsearchR(a, 5, 0, a.Length - 1));
Report(-31, BsearchR(a, -31, 0, a.Length - 1));
