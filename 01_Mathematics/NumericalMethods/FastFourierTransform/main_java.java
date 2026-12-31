// Rosetta Code: Fast Fourier transform - https://rosettacode.org/wiki/Fast_Fourier_transform
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Corrected as the page's C# solution describes: the bit-reversal loop covers the whole buffer and swaps each pair once (the page's
// loop is right for 8 values, not for 16); the bit count comes from numberOfTrailingZeros instead of a rounded quotient of logarithms.
import static java.lang.Math.*;

import java.util.Locale;
import java.util.StringJoiner;

public class Main {

    public static int bitReverse(int n, int bits) {
        int reversedN = n;
        int count = bits - 1;

        n >>= 1;
        while (n > 0) {
            reversedN = (reversedN << 1) | (n & 1);
            count--;
            n >>= 1;
        }

        return ((reversedN << count) & ((1 << bits) - 1));
    }

    static void fft(Complex[] buffer) {

        int bits = Integer.numberOfTrailingZeros(buffer.length);
        for (int j = 1; j < buffer.length; j++) {

            int swapPos = bitReverse(j, bits);
            if (swapPos <= j) continue;
            Complex temp = buffer[j];
            buffer[j] = buffer[swapPos];
            buffer[swapPos] = temp;
        }

        for (int N = 2; N <= buffer.length; N <<= 1) {
            for (int i = 0; i < buffer.length; i += N) {
                for (int k = 0; k < N / 2; k++) {

                    int evenIndex = i + k;
                    int oddIndex = i + k + (N / 2);
                    Complex even = buffer[evenIndex];
                    Complex odd = buffer[oddIndex];

                    double term = (-2 * PI * k) / (double) N;
                    Complex exp = (new Complex(cos(term), sin(term)).mult(odd));

                    buffer[evenIndex] = even.add(exp);
                    buffer[oddIndex] = even.sub(exp);
                }
            }
        }
    }

    public static void main(String[] args) {
        double[] input = {1.0, 1.0, 1.0, 1.0, 0.0, 0.0, 0.0, 0.0};

        Complex[] cinput = new Complex[input.length];
        for (int i = 0; i < input.length; i++)
            cinput[i] = new Complex(input[i], 0.0);

        fft(cinput);

        StringJoiner out = new StringJoiner(" ");
        for (Complex c : cinput) {
            out.add(c.toString());
        }
        System.out.println(out);
    }
}

class Complex {
    public final double re;
    public final double im;

    public Complex() {
        this(0, 0);
    }

    public Complex(double r, double i) {
        re = r;
        im = i;
    }

    public Complex add(Complex b) {
        return new Complex(this.re + b.re, this.im + b.im);
    }

    public Complex sub(Complex b) {
        return new Complex(this.re - b.re, this.im - b.im);
    }

    public Complex mult(Complex b) {
        return new Complex(this.re * b.re - this.im * b.im,
                this.re * b.im + this.im * b.re);
    }

    // the magnitude, like main_py.py
    @Override
    public String toString() {
        return String.format(Locale.ROOT, "%.3f", sqrt(re * re + im * im));
    }
}
