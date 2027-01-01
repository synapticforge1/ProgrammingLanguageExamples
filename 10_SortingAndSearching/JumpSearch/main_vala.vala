// Original example from this collection (not a Rosetta Code task): Jump search
// Transliterated from main_py.py.

int jump_search (int64[] a, int64 val) {
    int length = a.length;
    int jump = (int) Math.sqrt ((double) length);
    int left = 0, right = 0;
    while (left < length && a[left] <= val) {
        right = int.min (length - 1, left + jump);
        if (a[left] <= val && a[right] >= val) break;
        left += jump;
    }
    if (left >= length || a[left] > val) return -1;
    right = int.min (length - 1, right);
    for (int i = left; i <= right && a[i] <= val; i++) {
        if (a[i] == val) return i;
    }
    return -1;
}

void show (int64[] a, int64 val) {
    int index = jump_search (a, val);
    if (index >= 0) print ("%s: index %d\n", val.to_string (), index);
    else print ("%s: not in the list\n", val.to_string ());
}

void print_list (int64[] a) {
    string[] parts = {};
    foreach (int64 v in a) parts += v.to_string ();
    print ("[%s]\n", string.joinv (", ", parts));
}

void main () {
    int64[] numbers = {1, 2, 3, 4, 5, 6, 7, 8, 9};
    int64[] number_vals = {5, 1, 9, 0, 10};
    print_list (numbers);
    foreach (int64 val in number_vals) show (numbers, val);

    int64[] primes = {2, 3, 5, 7, 11, 13, 17, 19, 23, 29, 31};
    int64[] prime_vals = {2, 3, 13, 29, 31, 1, 12, 40};
    print_list (primes);
    foreach (int64 val in prime_vals) show (primes, val);
}
