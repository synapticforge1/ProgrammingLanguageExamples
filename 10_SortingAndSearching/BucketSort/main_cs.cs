// Original example from this collection (not a Rosetta Code task): Bucket sort
// Transliterated from main_py.py.
using System.Globalization;

static void InsertionSort(List<double> bucket)
{
    for (int i = 1; i < bucket.Count; i++)
    {
        double value = bucket[i];
        int j = i - 1;
        while (j >= 0 && value < bucket[j])
        {
            bucket[j + 1] = bucket[j];
            j--;
        }
        bucket[j + 1] = value;
    }
}

static List<double> BucketSort(double[] input)
{
    // Find the maximum value; it and the length of the list decide which value goes into which bucket
    int n = input.Length;
    double size = input.Max() / n;

    // Create n empty buckets
    var buckets = new List<double>[n];
    for (int x = 0; x < n; x++) buckets[x] = [];

    // Put the values into the buckets based on the size
    foreach (double x in input)
    {
        int j = (int)(x / size);
        buckets[j != n ? j : n - 1].Add(x);
    }

    // Sort the values within each bucket
    foreach (var bucket in buckets) InsertionSort(bucket);

    // Join the sorted buckets into a single list
    var output = new List<double>();
    foreach (var bucket in buckets) output.AddRange(bucket);
    return output;
}

static string Text(IEnumerable<double> numbers) =>
    "[" + string.Join(", ", numbers.Select(x => x.ToString("F2", CultureInfo.InvariantCulture))) + "]";

// The numbers must be 0 or more, with at least one above 0
double[][] lists = [[1.20, 0.22, 0.43, 0.36, 0.39, 0.27], [29, 3, 11.5, 7, 3, 50, 18.25, 25, 0, 7]];
foreach (var input in lists)
{
    Console.WriteLine("ORIGINAL LIST:");
    Console.WriteLine(Text(input));
    Console.WriteLine("SORTED LIST:");
    Console.WriteLine(Text(BucketSort(input)));
}
