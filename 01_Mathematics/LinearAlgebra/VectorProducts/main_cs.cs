// Rosetta Code: Vector products - https://rosettacode.org/wiki/Vector_products
// Based on the Rosetta Code C# solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md. System.Windows.Media.Media3D (WPF) is not available, so Vector3D is a small struct with the same members (DotProduct, CrossProduct); the output follows main_py.py.
using System;

struct Vector3D
{
    public double X, Y, Z;

    public Vector3D(double x, double y, double z) { X = x; Y = y; Z = z; }

    public static double DotProduct(Vector3D a, Vector3D b) => a.X * b.X + a.Y * b.Y + a.Z * b.Z;

    public static Vector3D CrossProduct(Vector3D a, Vector3D b) =>
        new Vector3D(a.Y * b.Z - a.Z * b.Y, a.Z * b.X - a.X * b.Z, a.X * b.Y - a.Y * b.X);

    public override string ToString() => $"({(long)X}, {(long)Y}, {(long)Z})";
}

class VectorProducts
{
    static double ScalarTripleProduct(Vector3D a, Vector3D b, Vector3D c)
    {
        return Vector3D.DotProduct(a, Vector3D.CrossProduct(b, c));
    }

    static Vector3D VectorTripleProduct(Vector3D a, Vector3D b, Vector3D c)
    {
        return Vector3D.CrossProduct(a, Vector3D.CrossProduct(b, c));
    }

    static void Main()
    {
        var a = new Vector3D(3, 4, 5);
        var b = new Vector3D(4, 3, 5);
        var c = new Vector3D(-5, -12, -13);

        Console.WriteLine($"a = {a};  b = {b};  c = {c}");
        Console.WriteLine($"a . b = {(long)Vector3D.DotProduct(a, b)}");
        Console.WriteLine($"a x b = {Vector3D.CrossProduct(a, b)}");
        Console.WriteLine($"a . (b x c) = {(long)ScalarTripleProduct(a, b, c)}");
        Console.WriteLine($"a x (b x c) = {VectorTripleProduct(a, b, c)}");
    }
}
