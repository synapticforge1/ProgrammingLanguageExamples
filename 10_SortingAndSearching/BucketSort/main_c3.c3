// Original example from this collection (not a Rosetta Code task): Bucket sort
// Transliterated from main_py.py.
module main;
import std::io;
import std::collections::list;

fn void insertion_sort(double[] bucket)
{
	for (int i = 1; i < bucket.len; i++)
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

// The result and the buckets live in the temporary allocator of the caller's @pool
fn double[] bucket_sort(double[] input)
{
	int n = (int)input.len;
	// Find the maximum value; it and the length of the list decide which value goes into which bucket
	double max_value = input[0];
	foreach (x : input) max_value = max(max_value, x);
	double size = max_value / n;

	// Create n empty buckets
	List{double}[] buckets = mem::temp_array(List{double}, n);
	foreach (&bucket : buckets) bucket.tinit();

	// Put the values into the buckets based on the size
	foreach (x : input)
	{
		int j = (int)(x / size);
		if (j == n) j = n - 1;
		buckets[j].push(x);
	}

	// Sort the values within each bucket
	foreach (&bucket : buckets) insertion_sort(bucket.array_view());

	// Join the sorted buckets into a single list
	double[] output = mem::temp_array(double, n);
	int k = 0;
	foreach (&bucket : buckets)
	{
		foreach (x : bucket.array_view()) output[k++] = x;
	}
	return output;
}

fn void show(double[] numbers)
{
	io::print("[");
	foreach (i, x : numbers)
	{
		if (i > 0) io::print(", ");
		io::printf("%.2f", x);
	}
	io::printn("]");
}

fn void main()
{
	// The numbers must be 0 or more, with at least one above 0
	double[] first = { 1.20, 0.22, 0.43, 0.36, 0.39, 0.27 };
	double[] second = { 29, 3, 11.5, 7, 3, 50, 18.25, 25, 0, 7 };
	double[][2] lists = { first, second };
	foreach (input : lists)
	{
		@pool()
		{
			io::printn("ORIGINAL LIST:");
			show(input);
			io::printn("SORTED LIST:");
			show(bucket_sort(input));
		};
	}
}
