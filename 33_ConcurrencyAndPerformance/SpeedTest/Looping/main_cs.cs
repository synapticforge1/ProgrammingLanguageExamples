// Original benchmark from this collection (not a Rosetta Code task): Looping
// Transliterated from main_py.py.
// Note (.NET 10): a single C# file is built as a debug program, so a speed test has to ask for optimized code.
#:property Optimize=true
using System.Diagnostics;
using System.Text;

static string Runner()
{
    // A pre-sized StringBuilder avoids repeated concatenation.
    var sb = new StringBuilder(8_000_000);
    for (int i = 1; i <= 1_000_000; i++)
    {
        sb.Append(i).Append(' ');
    }
    return sb.ToString();
}

var watch = Stopwatch.StartNew();
string output = Runner();
watch.Stop();

// The string itself is not printed (about 6.9 MB); a summary read back from it is.
int count = 0;
foreach (char c in output)
{
    if (c == ' ') count++;
}
int last = output.LastIndexOf(' ', output.Length - 2) + 1;
Console.WriteLine($"Built a string of {count} numbers: {output.Length} characters");
Console.WriteLine($"Last number: {output.Substring(last, output.Length - 1 - last)}");

Console.Error.WriteLine($"{watch.Elapsed.TotalMilliseconds} milli-s");
