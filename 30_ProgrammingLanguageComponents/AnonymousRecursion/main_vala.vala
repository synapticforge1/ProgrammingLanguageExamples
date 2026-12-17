// Rosetta Code: Anonymous recursion - https://rosettacode.org/wiki/Anonymous_recursion
// Transliterated from main_py.py (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Vala local functions cannot call themselves, so the helper is a lambda held in a local delegate variable.
delegate int IntFn(int n);

bool fib(int n, out int result) {
    IntFn? actual_fib = null;
    actual_fib = (m) => {
        if (m < 2) {
            return m;
        }
        return actual_fib(m - 1) + actual_fib(m - 2);
    };

    result = 0;
    if (n < 0) {
        return false;
    }
    result = actual_fib(n);
    return true;
}

void main() {
    int[] ns = {-1, 0, 1, 2, 3, 4, 5, 10};
    foreach (int n in ns) {
        int r;
        if (fib(n, out r)) {
            print("Fib(%d) = %d\n", n, r);
        } else {
            print("Fib(%d) = None\n", n);
        }
    }
}
