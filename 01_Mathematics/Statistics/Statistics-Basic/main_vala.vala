// Rosetta Code: Statistics/Basic - https://rosettacode.org/wiki/Statistics/Basic
// Transliterated from main_py.py (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Shared data (D29): minstd numbers (state starts at 1, state = state * 48271 mod 2147483647, number = state / 2147483647), one sequence through all five sizes.
int64 state = 1;

double next_number () {
    state = state * 48271 % 2147483647;
    return state / 2147483647.0;
}

void sd1 (double[] numbers, out double sd, out double mean) {
    sd = mean = 0;
    if (numbers.length == 0) return;
    double sum = 0;
    foreach (double n in numbers) sum += n;
    mean = sum / numbers.length;
    double squares = 0;
    foreach (double n in numbers) squares += (n - mean) * (n - mean);
    sd = Math.sqrt (squares / numbers.length);
}

void sd2 (double[] numbers, out double sd, out double mean) {
    sd = mean = 0;
    if (numbers.length == 0) return;
    double sx = 0, sxx = 0;
    int n = 0;
    foreach (double x in numbers) {
        sx += x;
        sxx += x * x;
        n += 1;
    }
    sd = Math.sqrt (n * sxx - sx * sx) / n;
    mean = sx / n;
}

void histogram (double[] numbers) {
    int h[10] = { 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 };
    int maxwidth = 50; // characters
    foreach (double n in numbers) h[(int) (n * 10)] += 1;
    int mx = 0;
    foreach (int i in h) mx = int.max (mx, i);
    print ("\n");
    for (int n = 0; n < 10; n++) {
        print ("%3.1f: %s\n", n / 10.0, string.nfill (h[n] * maxwidth / mx, '+'));
    }
    print ("\n");
}

void main () {
    for (int size = 10; size <= 100000; size *= 10) {
        var n = new double[size];
        for (int j = 0; j < size; j++) n[j] = next_number ();
        print ("\n##\n## %d numbers\n##\n", size);
        double sd, mean;
        sd1 (n, out sd, out mean);
        print ("  Naive  method: sd: %8.6f, mean: %8.6f\n", sd, mean);
        sd2 (n, out sd, out mean);
        print ("  Second method: sd: %8.6f, mean: %8.6f\n", sd, mean);
        histogram (n);
    }
}
