// Rosetta Code: Vector - https://rosettacode.org/wiki/Vector
// Based on the Rosetta Code C# solution (GFDL 1.3), adapted to the shared test data and output format (the output of main_py.py, each value rounded to 14 significant digits, D74). See ATTRIBUTION.md.
using System;
using System.Collections.Generic;
using System.Globalization;
using System.Linq;

namespace RosettaVectors
{
    public class Vector
    {
        public double[] store;
        public Vector(IEnumerable<double> init)
        {
            store = init.ToArray();
        }
        public Vector(double x, double y)
        {
            store = new double[] { x, y };
        }
        // the vector of the given slope and length, as main_py.py builds it
        static public Vector FromSlope(double slope, double length)
        {
            double angle = Math.Atan(slope);
            return new Vector(length * Math.Sin(angle), length * Math.Cos(angle));
        }
        static public Vector operator+(Vector v1, Vector v2)
        {
            return new Vector(v1.store.Zip(v2.store, (a, b) => a + b));
        }
        static public Vector operator -(Vector v1, Vector v2)
        {
            return new Vector(v1.store.Zip(v2.store, (a, b) => a - b));
        }
        static public Vector operator *(Vector v1, double scalar)
        {
            return new Vector(v1.store.Select(x => x * scalar));
        }
        static public Vector operator /(Vector v1, double scalar)
        {
            return new Vector(v1.store.Select(x => x / scalar));
        }
        // 14 significant digits ("E13" rounds the exact value, ties to even), shortest form, ".0" on whole numbers
        static string Fmt(double x)
        {
            var s = double.Parse(x.ToString("E13", CultureInfo.InvariantCulture), CultureInfo.InvariantCulture)
                .ToString("R", CultureInfo.InvariantCulture);
            return s.Contains('.') || s.Contains('E') ? s : s + ".0";
        }
        public override string ToString()
        {
            double x = store[0], y = store[1];
            return "Vector(slope=" + Fmt(y / x) + ", length=" + Fmt(Math.Sqrt(x * x + y * y)) + ")";
        }
    }
    class Program
    {
        static void Main(string[] args)
        {
            var v1 = Vector.FromSlope(1, 1);
            Console.WriteLine("Pretty print:");
            Console.WriteLine(v1);
            Console.WriteLine();
            Console.WriteLine("Addition:");
            var v2 = v1 + v1;
            Console.WriteLine(v2);
            Console.WriteLine();
            Console.WriteLine("Subtraction:");
            Console.WriteLine(v2 - v1);
            Console.WriteLine();
            Console.WriteLine("Multiplication:");
            Console.WriteLine(v1 * 2);
            Console.WriteLine();
            Console.WriteLine("Division:");
            Console.WriteLine(v2 / 2);
        }
    }
}
