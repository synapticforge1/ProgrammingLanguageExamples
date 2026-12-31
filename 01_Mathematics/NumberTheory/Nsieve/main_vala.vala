// Original benchmark from this collection (not a Rosetta Code task): Nsieve
// Transliterated from main_py.py (not a Rosetta Code task). See ATTRIBUTION.md.
void nsieve (int n) {
    int count = 0;
    var flags = new bool[n];
    for (int i = 2; i < n; i++) {
        if (!flags[i]) {
            count++;
            for (int j = i << 1; j < n; j += i) flags[j] = true;
        }
    }
    print ("Primes up to %8d %8d\n", n, count);
}

void main (string[] args) {
    int n = args.length > 1 ? int.parse (args[1]) : 4;
    for (int i = 0; i < 3; i++) nsieve (10000 << (n - i));
}
