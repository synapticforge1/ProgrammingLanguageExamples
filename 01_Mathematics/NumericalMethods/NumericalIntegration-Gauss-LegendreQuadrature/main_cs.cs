// Rosetta Code: Numerical integration/Gauss-Legendre Quadrature - https://rosettacode.org/wiki/Numerical_integration/Gauss-Legendre_Quadrature
// Based on the Rosetta Code C# solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// The rule runs for 3 to 9 nodes. The listing of the roots and weights is left out.
using System;
using System.Globalization;

public class Program {

    public static double[][] legeCoef(int N) {
        //Initialising Jagged Array
        double[][] lcoef = new double[N+1][];
        for (int i=0; i < lcoef.Length; ++i)
            lcoef[i] = new double[N+1];


        lcoef[0][0] = lcoef[1][1] = 1;
        for (int n = 2; n <= N; n++) {
            lcoef[n][0] = -(n - 1) * lcoef[n - 2][0] / n;
            for (int i = 1; i <= n; i++)
                lcoef[n][i] = ((2*n - 1) * lcoef[n-1][i-1]
                               - (n-1) * lcoef[n-2][i] ) / n;
        }
        return lcoef;
    }


    static double legeEval(double[][] lcoef, int N, double x) {
        double s = lcoef[N][N];
        for (int i = N; i > 0; --i)
            s = s * x + lcoef[N][i-1];
        return s;
    }

    static double legeDiff(double[][] lcoef, int N, double x) {
        return N * (x * legeEval(lcoef, N, x) - legeEval(lcoef, N-1, x)) / (x*x - 1);
    }

    static void legeRoots(double[][] lcoef, int N, out double[] lroots,  out double[] weight) {
        lroots = new double[N];
        weight = new double[N];

        double x, x1;
        for (int i = 1; i <= N; i++) {
            x = Math.Cos(Math.PI * (i - 0.25) / (N + 0.5));
            // Note (64-bit floats): waiting for x == x1 can loop forever between neighbouring doubles, so a step of 1e-14 ends the loop.
            do {
                x1 = x;
                x -= legeEval(lcoef, N, x) / legeDiff(lcoef, N, x);
            }
            while (Math.Abs(x - x1) > 1e-14);
            lroots[i-1] = x;

            x1 = legeDiff(lcoef, N, x);
            weight[i-1] = 2 / ((1 - x*x) * x1*x1);
        }
    }

    static double legeInte(Func<Double, Double> f, int N, double[] weights, double[] lroots, double a, double b) {
        double c1 = (b - a) / 2, c2 = (b + a) / 2, sum = 0;
        for (int i = 0; i < N; i++)
            sum += weights[i] * f.Invoke(c1 * lroots[i] + c2);
        return c1 * sum;
    }

    //..................Main...............................
    public static void Main() {
        for (int N = 3; N <= 9; N++) {
            var lcoeff = legeCoef(N);

            double[] roots;
            double[] weights;
            legeRoots(lcoeff, N, out roots, out weights);

            var integrateResult = legeInte(x=>Math.Exp(x), N, weights, roots, -3, 3);

            // G10: 10 significant digits without trailing zeros
            Console.WriteLine(N + "   " + integrateResult.ToString("G10", CultureInfo.InvariantCulture));
        }
    }
}
