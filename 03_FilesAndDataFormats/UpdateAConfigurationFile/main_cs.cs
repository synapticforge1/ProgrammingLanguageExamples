// Rosetta Code: Update a configuration file - https://rosettacode.org/wiki/Update_a_configuration_file
// Transliterated from main_py.py (Rosetta Code has no C# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Works in a fresh work_cs/ folder (D82): copies rsc/config.txt there, updates that file in place, prints it back and removes work_cs/ (retries removal: Windows can briefly hold a deleted file).
using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using System.Text;
using System.Text.RegularExpressions;

Console.OutputEncoding = new UTF8Encoding(false);
var contents = new List<Entry>();
var options = new Dictionary<string, Entry>();
var reOption = new Regex(@"^\s*(;*)\s*(\w+)(?:\s+(.+?))?\s*$", RegexOptions.ECMAScript);

Entry AddOption(string name, string? value, bool disabled)
{
    name = name.ToUpperInvariant();
    var opt = new Entry(name, value, true, disabled);
    options[name] = opt;
    contents.Add(opt);
    return opt;
}

void SetOption(string name, string? value, bool disabled)
{
    if (options.TryGetValue(name.ToUpperInvariant(), out var opt))
    {
        opt.Value = value;
        opt.Disabled = disabled;
    }
    else AddOption(name, value, disabled);
}

void ParseLine(string line)
{
    // keep printable ASCII (and white space) only, like Python's string.printable
    var s = new string(line.Trim().Where(c => (c >= 32 && c < 127) || (c >= 9 && c <= 13)).ToArray());
    var m = reOption.Match(s);
    if (m.Success)
    {
        var name = m.Groups[2].Value.ToUpperInvariant();
        if (!options.ContainsKey(name))
            AddOption(name, m.Groups[3].Success ? m.Groups[3].Value : null, m.Groups[1].Value.Length > 0);
    }
    else if (!s.StartsWith(';'))
        contents.Add(new Entry(line.TrimEnd(), null, false, false));
}

// Remove the work folder, retrying (Windows can briefly hold a deleted file).
void RemoveWork()
{
    for (int i = 0; i < 50; i++)
    {
        try { if (Directory.Exists("work_cs")) Directory.Delete("work_cs", true); } catch (Exception) { }
        bool there = true;
        try { there = Directory.Exists("work_cs"); } catch (Exception) { }
        if (!there) return;
        System.Threading.Thread.Sleep(20);
    }
    if (Directory.Exists("work_cs")) Directory.Delete("work_cs", true);
}

RemoveWork();
Directory.CreateDirectory("work_cs");
File.Copy("rsc/config.txt", "work_cs/config.txt");
foreach (var line in File.ReadLines("work_cs/config.txt")) ParseLine(line);
SetOption("needspeeling", null, true);
SetOption("seedsremoved", null, false);
SetOption("numberofbananas", "1024", false);
SetOption("numberofstrawberries", "62000", false);
File.WriteAllText("work_cs/config.txt", string.Join("\n", contents.Select(e => e.Render())) + "\n");
Console.Write(File.ReadAllText("work_cs/config.txt"));
RemoveWork();

class Entry(string text, string? value, bool isOption, bool disabled)
{
    public string Text = text; // the line, or the option name
    public string? Value = value;
    public bool Disabled = disabled;
    public string Render() => isOption ? (Disabled ? "; " : "") + Text + (Value == null ? "" : " " + Value) : Text;
}
