// Rosetta Code: Assertions - https://rosettacode.org/wiki/Assertions
// Transliterated from main_py.py (Rosetta Code has no C# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Debug.Assert is checked in Debug builds (the default for dotnet build and dotnet run).
using System.Diagnostics;

int x = 42;
Debug.Assert(x == 42);
Console.WriteLine("Assertion passed: the value is 42");
// Debug.Assert(x == 5);  -> reports the failed assertion and stops the program
