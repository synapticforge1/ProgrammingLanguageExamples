// Rosetta Code: Variable size/Get - https://rosettacode.org/wiki/Variable_size/Get
// Based on the Rosetta Code C# solution (GFDL 1.3), adapted to top-level statements and more types. See ATTRIBUTION.md.
using System;

int i = sizeof(int);
Console.WriteLine("int: " + i);
Console.WriteLine("byte: " + sizeof(byte));
Console.WriteLine("short: " + sizeof(short));
Console.WriteLine("long: " + sizeof(long));
Console.WriteLine("float: " + sizeof(float));
Console.WriteLine("double: " + sizeof(double));
Console.WriteLine("decimal: " + sizeof(decimal));
Console.WriteLine("char: " + sizeof(char));
Console.WriteLine("bool: " + sizeof(bool));
Console.WriteLine("IntPtr: " + IntPtr.Size);
