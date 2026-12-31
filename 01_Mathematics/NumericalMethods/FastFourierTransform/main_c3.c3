// Rosetta Code: Fast Fourier transform - https://rosettacode.org/wiki/Fast_Fourier_transform
// Transliterated from main_py.py (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;
import std::math;

// writes the transform of x into out; both hold the same power of two of values, at most 64
fn void fft(Complex[] x, Complex[] out)
{
    sz n = x.len;
    if (n <= 1)
    {
        out[0] = x[0];
        return;
    }
    sz half = n / 2;
    Complex[32] evens;
    Complex[32] odds;
    for (sz i = 0; i < half; i++)
    {
        evens[i] = x[2 * i];
        odds[i] = x[2 * i + 1];
    }
    Complex[32] even;
    Complex[32] odd;
    fft(evens[:half], even[:half]);
    fft(odds[:half], odd[:half]);
    for (sz k = 0; k < half; k++)
    {
        double angle = -2 * math::PI * (double)k / (double)n;
        Complex t = (Complex){ math::cos(angle), math::sin(angle) } * odd[k];
        out[k] = even[k] + t;
        out[k + half] = even[k] - t;
    }
}

fn void main()
{
    Complex[8] x = { { 1, 0 }, { 1, 0 }, { 1, 0 }, { 1, 0 }, { 0, 0 }, { 0, 0 }, { 0, 0 }, { 0, 0 } };
    Complex[8] result;
    fft(&x, &result);
    foreach (i, f : result)
    {
        if (i > 0) { io::print(" "); }
        io::printf("%.3f", math::sqrt(f.r * f.r + f.c * f.c));
    }
    io::printn();
}
