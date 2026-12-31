// Rosetta Code: Verify distribution uniformity/Naive - https://rosettacode.org/wiki/Verify_distribution_uniformity/Naive
// Transliterated from main_c.c (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Shared data (D29): the five-sided dice come from the minstd generator (state starts at 1, state = state * 48271 mod 2147483647, face = 1 + the whole part of state * 5 / 2147483647), one state for both runs.
const int64 M = 2147483647;
int64 state;

delegate int Generator();

int dice5() {
    state = state * 48271 % M;
    return (int) (state * 5 / M) + 1;
}

/* assumes gen() returns a value from 1 to n; tolerance is in percent */
bool check(Generator gen, int n, int count, double tolerance) {
    var bins = new int[n];
    for (int i = 0; i < count; i++) {
        // Note (Vala 0.56): `bins[gen() - 1]++` calls gen() twice, once to read and once to write, so call it first.
        int face = gen();
        bins[face - 1]++;
    }

    int expected = count / n;
    int max_error = (int) (expected * tolerance / 100.0);
    print("Repetitions = %d, Expected = %d\n", count, expected);
    print("Tolerance = %g%%, Max Error = %d\n\n", tolerance, max_error);
    print("Integer   Occurrences   Error  Acceptable\n");
    bool flat = true;
    for (int i = 0; i < n; i++) {
        int error = (bins[i] - expected).abs();
        bool ok = error <= max_error;
        if (!ok) flat = false;
        print("  %d        %5d      %5d     %s\n", i + 1, bins[i], error, ok ? "Yes" : "No");
    }
    return flat;
}

void main() {
    state = 1;
    bool flat = check(dice5, 5, 1000000, 0.5);
    print("\nAcceptable overall: %s\n", flat ? "Yes" : "No");
    print("\n");
    flat = check(dice5, 5, 100000, 0.5);
    print("\nAcceptable overall: %s\n", flat ? "Yes" : "No");
}
