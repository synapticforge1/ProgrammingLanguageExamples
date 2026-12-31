// Rosetta Code: Compiler/Simple file inclusion pre processor - https://rosettacode.org/wiki/Compiler/Simple_file_inclusion_pre_processor
// Transliterated from main_py.py (Rosetta Code has no C# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Syntax: include("file") with whitespace on both sides; one pass, no nested includes. Reads args[0] or rsc/input.txt.
using System.Text.RegularExpressions;

string input = File.ReadAllText(args.Length > 0 ? args[0] : "rsc/input.txt");
string output = Regex.Replace(input, "(\\s)include\\(\"([^\"]+)\"\\)(\\s)", m =>
{
    try
    {
        return m.Groups[1].Value + File.ReadAllText(m.Groups[2].Value) + m.Groups[3].Value;
    }
    catch (Exception y)
    {
        Console.Error.WriteLine("Warning: " + y.Message);
        return m.Value;
    }
});
Console.Out.Write(output);
Console.Out.Flush();
