// Rosetta Code: Array concatenation - https://rosettacode.org/wiki/Array_concatenation
// Based on the Rosetta Code C# solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
int[] a = { 1, 2, 3, 4, 5 };
int[] b = { 6, 6, 6, 6, 6 };

int[] c = new int[a.Length + b.Length];
a.CopyTo(c, 0);
b.CopyTo(c, a.Length);

static string Show(int[] v) => "[" + string.Join(", ", v) + "]";
System.Console.WriteLine($"{Show(a)} ~ {Show(b)} => {Show(c)}");
