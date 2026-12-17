// Rosetta Code: Variable size/Set - https://rosettacode.org/wiki/Variable_size/Set
// Transliterated from main_go.go (Rosetta Code has no C# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// C# has no single-precision complex type: ComplexF is a struct of two floats, sized with Unsafe.SizeOf.
using System;
using System.Numerics;
using System.Runtime.CompilerServices;

int i = 5;
char r = '5';
double f = 5.0;
Complex c = new Complex(0, 5);
Console.WriteLine($"i: {sizeof(int)} bytes");
Console.WriteLine($"r: {sizeof(char)} bytes");
Console.WriteLine($"f: {sizeof(double)} bytes");
Console.WriteLine($"c: {Unsafe.SizeOf<Complex>()} bytes");
sbyte iMin = 5;
byte rMin = (byte)'5';
float fMin = 5.0f;
ComplexF cMin = new ComplexF(0, 5);
Console.WriteLine($"iMin: {sizeof(sbyte)} bytes");
Console.WriteLine($"rMin: {sizeof(byte)} bytes");
Console.WriteLine($"fMin: {sizeof(float)} bytes");
Console.WriteLine($"cMin: {Unsafe.SizeOf<ComplexF>()} bytes");

struct ComplexF
{
    public float Re, Im;
    public ComplexF(float re, float im) { Re = re; Im = im; }
}
