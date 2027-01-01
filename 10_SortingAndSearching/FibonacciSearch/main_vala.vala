// Original example from this collection (not a Rosetta Code task): Fibonacci search
// Transliterated from main_py.py.
int fibonacci_search (int64[] lys, int64 val) {
    int fib_m_minus_2 = 0;
    int fib_m_minus_1 = 1;
    int fib_m = fib_m_minus_1 + fib_m_minus_2;
    while (fib_m < lys.length) {
        fib_m_minus_2 = fib_m_minus_1;
        fib_m_minus_1 = fib_m;
        fib_m = fib_m_minus_1 + fib_m_minus_2;
    }
    int index = -1;
    while (fib_m > 1) {
        int i = int.min (index + fib_m_minus_2, lys.length - 1);
        if (lys[i] < val) {
            fib_m = fib_m_minus_1;
            fib_m_minus_1 = fib_m_minus_2;
            fib_m_minus_2 = fib_m - fib_m_minus_1;
            index = i;
        } else if (lys[i] > val) {
            fib_m = fib_m_minus_2;
            fib_m_minus_1 = fib_m_minus_1 - fib_m_minus_2;
            fib_m_minus_2 = fib_m - fib_m_minus_1;
        } else {
            return i;
        }
    }
    if (fib_m_minus_1 != 0 && index < lys.length - 1 && lys[index + 1] == val) return index + 1;
    return -1;
}

void show (int64[] lys, int64 val) {
    int index = fibonacci_search (lys, val);
    if (index >= 0) print ("%s: index %d\n", val.to_string (), index);
    else print ("%s: not in the list\n", val.to_string ());
}

void print_list (int64[] lys) {
    string[] items = {};
    foreach (int64 v in lys) items += v.to_string ();
    print ("[%s]\n", string.joinv (", ", items));
}

void main () {
    int64[] numbers = { 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11 };
    int64[] number_vals = { 6, 1, 11, 0, 12 };
    print_list (numbers);
    foreach (int64 val in number_vals) show (numbers, val);

    int64[] primes = { 2, 3, 5, 7, 11, 13, 17, 19, 23, 29, 31 };
    int64[] prime_vals = { 2, 3, 13, 29, 31, 1, 12, 40 };
    print_list (primes);
    foreach (int64 val in prime_vals) show (primes, val);
}
