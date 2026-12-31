// Rosetta Code: Monte Carlo methods - https://rosettacode.org/wiki/Monte_Carlo_methods
// Transliterated from main_py.py (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Shared data (D29): random numbers from the minstd generator (state starts at 1, state = state * 48271 mod 2147483647), one state for all three runs.
// A coordinate is u = 2 * state - 2147483647, that is x = u / 2147483647 between -1 and 1; u * u + v * v < 2147483647^2 fits in 64 bits, so no rounding decides a throw.
const int64 M = 2147483647;
int64 state;

int64 coordinate() {
    state = state * 48271 % M;
    return 2 * state - M;
}

double estimate_pi(int throws) {
    int hits = 0;
    for (int p = 0; p < throws; p++) {
        int64 x = coordinate();
        int64 y = coordinate();
        if (x * x + y * y < M * M) hits++;
    }
    return 4.0 * hits / throws;
}

void main() {
    state = 1;
    foreach (int throws in new int[] { 1000, 1000000, 10000000 }) {
        print("%.7f\n", estimate_pi(throws));
    }
}
