// Rosetta Code: Quickselect algorithm - https://rosettacode.org/wiki/Quickselect_algorithm
// Transliterated from main_py.py (Rosetta Code has no C# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
static int Partition(int[] v, int left, int right, int pivotIndex)
{
    int pivotValue = v[pivotIndex];
    (v[pivotIndex], v[right]) = (v[right], v[pivotIndex]);
    int store = left;
    for (int i = left; i < right; i++)
    {
        if (v[i] < pivotValue) { (v[store], v[i]) = (v[i], v[store]); store++; }
    }
    (v[right], v[store]) = (v[store], v[right]);
    return store;
}

// k-th smallest (0-based); the middle pivot keeps the run deterministic
static int Select(int[] v, int k)
{
    int left = 0, right = v.Length - 1;
    while (true)
    {
        if (left == right) return v[left];
        int pn = Partition(v, left, right, (left + right) / 2);
        int dist = pn - left;
        if (dist == k) return v[pn];
        if (k < dist) right = pn - 1;
        else { k -= dist + 1; left = pn + 1; }
    }
}

int[] v = { 9, 8, 7, 6, 5, 0, 1, 2, 3, 4 };
Console.WriteLine("[" + string.Join(", ", Enumerable.Range(0, 10).Select(i => Select((int[])v.Clone(), i))) + "]");
