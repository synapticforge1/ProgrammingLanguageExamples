// Rosetta Code: Variables - https://rosettacode.org/wiki/Variables
// Based on the Rosetta Code C# solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
using System.Globalization;

static void Show(object example1, double example2, bool example3, string example4) =>
    Console.WriteLine($"{example1} {example2.ToString("F1", CultureInfo.InvariantCulture)} {(example3 ? "True" : "False")} {example4}");

object example1 = 3;        // RC: int a = 4;
double example2 = 3.0;
bool example3;              // RC: int b;
string example4 = "hello";

example3 = true;           // RC: b = 5;
Show(example1, example2, example3, example4);

example1 = "goodbye";      // an object variable can refer to a value of another type
Show(example1, example2, example3, example4);
