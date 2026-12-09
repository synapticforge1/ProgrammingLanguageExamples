// Rosetta Code: Sorting algorithms/Circle sort - https://rosettacode.org/wiki/Sorting_algorithms/Circle_sort
// Based on the Rosetta Code C# solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
using System;

static int CircleSortR(int[] arr, int lo, int hi, int numSwaps)
{
    if (lo == hi)
        return numSwaps;

    var high = hi;
    var low = lo;
    var mid = (hi - lo) / 2;

    while (lo < hi)
    {
        if (arr[lo] > arr[hi])
        {
            (arr[lo], arr[hi]) = (arr[hi], arr[lo]);
            numSwaps++;
        }
        lo++;
        hi--;
    }

    if (lo == hi && arr[lo] > arr[hi + 1])
    {
        (arr[lo], arr[hi + 1]) = (arr[hi + 1], arr[lo]);
        numSwaps++;
    }

    numSwaps = CircleSortR(arr, low, low + mid, numSwaps);
    numSwaps = CircleSortR(arr, low + mid + 1, high, numSwaps);

    return numSwaps;
}

static void SortArray(int[] array)
{
    if (array.Length > 0)
        while (CircleSortR(array, 0, array.Length - 1, 0) != 0)
            continue;
}

var a = new[] { 5, -1, 101, -4, 0, 1, 8, 6, 2, 3 };
Console.WriteLine(string.Join(" ", a));
SortArray(a);
Console.WriteLine(string.Join(" ", a));
