// Rosetta Code: Fast Fourier transform - https://rosettacode.org/wiki/Fast_Fourier_transform
// Transliterated from main_py.py (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// GLib has no complex type, so a small struct holds the two parts.

struct Cplx { // not "Complex": in the generated C that becomes the keyword _Complex
    double re;
    double im;
}

Cplx[] fft (Cplx[] x) {
    int N = x.length;
    if (N <= 1) return x;
    var evens = new Cplx[N / 2];
    var odds = new Cplx[N / 2];
    for (int i = 0; i < N / 2; i++) {
        evens[i] = x[2 * i];
        odds[i] = x[2 * i + 1];
    }
    var even = fft (evens);
    var odd = fft (odds);
    var result = new Cplx[N];
    for (int k = 0; k < N / 2; k++) {
        double angle = -2 * Math.PI * k / N;
        double c = Math.cos (angle);
        double s = Math.sin (angle);
        Cplx t = { c * odd[k].re - s * odd[k].im, c * odd[k].im + s * odd[k].re };
        result[k] = { even[k].re + t.re, even[k].im + t.im };
        result[k + N / 2] = { even[k].re - t.re, even[k].im - t.im };
    }
    return result;
}

void main () {
    double[] input = { 1.0, 1.0, 1.0, 1.0, 0.0, 0.0, 0.0, 0.0 };
    var x = new Cplx[input.length];
    for (int i = 0; i < input.length; i++) x[i] = { input[i], 0.0 };
    string[] parts = {};
    foreach (Cplx f in fft (x)) {
        parts += "%.3f".printf (Math.sqrt (f.re * f.re + f.im * f.im));
    }
    print ("%s\n", string.joinv (" ", parts));
}
