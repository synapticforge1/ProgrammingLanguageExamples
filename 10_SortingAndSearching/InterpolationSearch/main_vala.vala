// Original example from this collection (not a Rosetta Code task): Interpolation search
// Transliterated from main_py.py.

int interpolation_search (int64[] a, int64 val) {
    int low = 0, high = a.length - 1;
    while (low <= high && val >= a[low] && val <= a[high]) {
        if (a[low] == a[high]) return low; // val lies between two equal numbers, so it is that number
        int index = low + (int) ((double) (high - low) / (double) (a[high] - a[low]) * (double) (val - a[low]));
        if (a[index] == val) return index;
        if (a[index] < val) low = index + 1;
        else high = index - 1;
    }
    return -1;
}

void show (int64[] a, int64 val) {
    int index = interpolation_search (a, val);
    if (index >= 0) print ("%s: index %d\n", val.to_string (), index);
    else print ("%s: not in the list\n", val.to_string ());
}

void print_list (int64[] a) {
    string[] parts = {};
    foreach (int64 v in a) parts += v.to_string ();
    print ("[%s]\n", string.joinv (", ", parts));
}

void main () {
    int64[] numbers = {1, 2, 3, 4, 5, 6, 7, 8};
    int64[] number_vals = {6, 1, 8, 0, 9};
    print_list (numbers);
    foreach (int64 val in number_vals) show (numbers, val);

    int64[] primes = {2, 3, 5, 7, 11, 13, 17, 19, 23, 29, 31};
    int64[] prime_vals = {2, 3, 13, 29, 31, 1, 12, 40};
    print_list (primes);
    foreach (int64 val in prime_vals) show (primes, val);

    int64[] single = {4};
    print_list (single);
    show (single, 4);
}
