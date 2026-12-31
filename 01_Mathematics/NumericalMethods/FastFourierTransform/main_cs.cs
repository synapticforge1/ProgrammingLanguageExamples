// Rosetta Code: Fast Fourier transform - https://rosettacode.org/wiki/Fast_Fourier_transform
// Adapted from the Rosetta Code C# solution (GFDL 1.3), updated for .NET 10 (the page's code does not compile: bits is declared only in its disabled block). See ATTRIBUTION.md.
// The page's corrected bit-reversal loop is used; bits comes from BitOperations.Log2, because a rounded Math.Log could truncate to one too few.
using System;
using System.Globalization;
using System.Linq;
using System.Numerics;

// Fast Fourier Transform in C#
public class Program {

    /* Performs a Bit Reversal Algorithm on a postive integer
     * for given number of bits
     * e.g. 011 with 3 bits is reversed to 110 */
    public static int BitReverse(int n, int bits) {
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

    /* Uses Cooley-Tukey iterative in-place algorithm with radix-2 DIT case
     * assumes no of points provided are a power of 2 */
    public static void FFT(Complex[] buffer) {
        int bits = BitOperations.Log2((uint)buffer.Length);
        for (int j = 1; j < buffer.Length; j++)
        {
            int swapPos = BitReverse(j, bits);
            if (swapPos <= j)
            {
                continue; // already swapped when j was swapPos
            }
            var temp = buffer[j];
            buffer[j] = buffer[swapPos];
            buffer[swapPos] = temp;
        }

        for (int N = 2; N <= buffer.Length; N <<= 1) {
            for (int i = 0; i < buffer.Length; i += N) {
                for (int k = 0; k < N / 2; k++) {

                    int evenIndex = i + k;
                    int oddIndex = i + k + (N / 2);
                    var even = buffer[evenIndex];
                    var odd = buffer[oddIndex];

                    double term = -2 * Math.PI * k / (double)N;
                    Complex exp = new Complex(Math.Cos(term), Math.Sin(term)) * odd;

                    buffer[evenIndex] = even + exp;
                    buffer[oddIndex] = even - exp;

                }
            }
        }
    }

    public static void Main(string[] args) {
        Complex[] input = {1.0, 1.0, 1.0, 1.0, 0.0, 0.0, 0.0, 0.0};

        FFT(input);

        Console.WriteLine(string.Join(" ", input.Select(c => Complex.Abs(c).ToString("F3", CultureInfo.InvariantCulture))));
    }
}
