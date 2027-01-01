// Original example from this collection (not a Rosetta Code task): Exponential search
// Transliterated from main_py.py.
int binary_search (int64[] lys, int64 val) {
    int first = 0;
    int last = lys.length - 1;
    int index = -1;
    while (first <= last && index == -1) {
        int mid = (first + last) / 2;
        if (lys[mid] == val) index = mid;
        else if (val < lys[mid]) last = mid - 1;
        else first = mid + 1;
    }
    return index;
}

int exponential_search (int64[] lys, int64 val) {
    if (lys[0] == val) return 0;
    int index = 1;
    while (index < lys.length && lys[index] <= val) index *= 2;
    return binary_search (lys[0:int.min (index, lys.length)], val);
}

void show (int64[] lys, int64 val) {
    int index = exponential_search (lys, val);
    if (index >= 0) print ("%s: index %d\n", val.to_string (), index);
    else print ("%s: not in the list\n", val.to_string ());
}

void print_list (int64[] lys) {
    string[] items = {};
    foreach (int64 v in lys) items += v.to_string ();
    print ("[%s]\n", string.joinv (", ", items));
}

void main () {
    int64[] numbers = { 1, 2, 3, 4, 5, 6, 7, 8 };
    int64[] number_vals = { 3, 1, 8, 0, 9 };
    print_list (numbers);
    foreach (int64 val in number_vals) show (numbers, val);

    int64[] primes = { 2, 3, 5, 7, 11, 13, 17, 19, 23, 29, 31 };
    int64[] prime_vals = { 2, 3, 13, 29, 31, 1, 12, 40 };
    print_list (primes);
    foreach (int64 val in prime_vals) show (primes, val);
}
