// Rosetta Code: Euler method - https://rosettacode.org/wiki/Euler_method
// Based on the Rosetta Code C# solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Prints the one table that main_py.py prints (step 10, one line per step); the steps 2 and 5 and the analytic solution are left out. float became double: 20.017496 is only two float steps away from the rounding border 20.0175.
using System;
using System.Globalization;

namespace prog
{
    class MainClass
    {
        const double T0 = 100;
        const double TR = 20;
        const double k = 0.07;
        const double delta_t = 10;
        const int n = 100;

        public delegate double func(double t);
        static double NewtonCooling(double t)
        {
            return -k * (t - TR);
        }

        public static void Main(string[] args)
        {
            func f = new func(NewtonCooling);
            Euler(f, T0, n, delta_t);
        }

        public static void Euler(func f, double y, int n, double h)
        {
            for (double x = 0; x <= n; x += h)
            {
                Console.WriteLine(string.Format(CultureInfo.InvariantCulture, "{0,6:F3} {1,6:F3}", x, y));
                y += h * f(y);
            }
        }
    }
}
