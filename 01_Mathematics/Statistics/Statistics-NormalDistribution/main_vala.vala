// Rosetta Code: Statistics/Normal distribution - https://rosettacode.org/wiki/Statistics/Normal_distribution
// Transliterated from main_py.py (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Shared data (D29): uniform values u = state / 2147483647 from the minstd generator (state starts at 1, state = state * 48271 mod 2147483647).
// Box-Muller: each pair u1, u2 gives mean + r * cos(2 pi u2), then mean + r * sin(2 pi u2), with r = stddev * sqrt(-2 ln u1).
// Nine decimals (D74): later ones depend on the order of the additions and on the math library.
// Native support: none in GLib (Random.double_range is uniform); GSL has Randist.gaussian.
uint64 state = 1;

// the next uniform value, never 0
double uniform () {
    state = state * 48271 % 2147483647;
    return state / 2147483647.0;
}

double[] normal_values (double mean, double stddev, int size) {
    double[] data = new double[size];
    for (int i = 0; i < size; i += 2) {
        double r = stddev * Math.sqrt (-2 * Math.log (uniform ()));
        double angle = 2 * Math.PI * uniform ();
        data[i] = mean + r * Math.cos (angle);
        if (i + 1 < size) data[i + 1] = mean + r * Math.sin (angle);
    }
    return data;
}

void main () {
    double[] data = normal_values (50, 4, 100000);

    double sum = 0, squares = 0;
    double min_val = data[0], max_val = data[0];
    foreach (double x in data) {
        sum += x;
        min_val = double.min (min_val, x);
        max_val = double.max (max_val, x);
    }
    double mn = sum / data.length;
    foreach (double x in data) {
        squares += (x - mn) * (x - mn);
    }
    double sd = Math.sqrt (squares / data.length);
    print ("Sample mean = %.9f; Stddev = %.9f; max = %.9f; min = %.9f for %d values\n", mn, sd, max_val, min_val, data.length);

    // Histogram calculation
    int[] bins = new int[50];
    double bin_width = (max_val - min_val) / bins.length;
    foreach (double value in data) {
        int bin_index = int.min ((int) ((value - min_val) / bin_width), bins.length - 1); // the largest value lies on the last edge
        bins[bin_index]++;
    }

    print ("Histogram data:\n");
    for (int index = 0; index < bins.length; index++) {
        double bin_start = min_val + index * bin_width;
        print ("Bin %d: [%.2f, %.2f] Count: %d\n", index + 1, bin_start, bin_start + bin_width, bins[index]);
    }
}
