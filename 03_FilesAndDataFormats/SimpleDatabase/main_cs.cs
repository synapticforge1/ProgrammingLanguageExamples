// Rosetta Code: Simple database - https://rosettacode.org/wiki/Simple_database
// Transliterated from main_py.py (Rosetta Code's C# solution uses other commands and a different record format, so it cannot print the shared output). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Works on a copy of rsc/simdb.csv in work_cs/ (D82, removed at the end; removal retries because Windows can briefly hold a deleted file). -h help text and Python's repr quoting rules are not reproduced.
using System.Text;

Console.OutputEncoding = new UTF8Encoding(false);
var stdout = new StreamWriter(Console.OpenStandardOutput(), new UTF8Encoding(false)) { AutoFlush = false, NewLine = "\n" };
const string Work = "work_cs", Db = "work_cs/simdb.csv";

RemoveWork();
Directory.CreateDirectory(Work);
File.Copy("rsc/simdb.csv", Db, true);
var parsed = ParseArgs(args.ToList());
if (parsed != null)
{
    if (parsed.Interactive) StartInteractive(); else RunLogic(parsed);
}
RemoveWork();
stdout.Flush();
return;

// ---- CSV (quotes, doubled quotes, commas) ----
static List<List<string>> ParseCsv(string s)
{
    var rows = new List<List<string>>();
    var row = new List<string>();
    var f = new StringBuilder();
    bool inq = false, any = false;
    for (int i = 0; i < s.Length; i++)
    {
        char c = s[i];
        if (inq)
        {
            if (c == '"') { if (i + 1 < s.Length && s[i + 1] == '"') { f.Append('"'); i++; } else inq = false; }
            else f.Append(c);
        }
        else if (c == '"') { inq = true; any = true; }
        else if (c == ',') { row.Add(f.ToString()); f.Clear(); any = true; }
        else if (c == '\n' || c == '\r')
        {
            if (c == '\r' && i + 1 < s.Length && s[i + 1] == '\n') i++;
            if (any || f.Length > 0) { row.Add(f.ToString()); rows.Add(row); }
            row = new List<string>(); f.Clear(); any = false;
        }
        else { f.Append(c); any = true; }
    }
    if (any || f.Length > 0) { row.Add(f.ToString()); rows.Add(row); }
    return rows;
}

static string CsvLine(IEnumerable<string> row) =>
    string.Join(",", row.Select(f => f.IndexOfAny(new[] { ',', '"', '\r', '\n' }) >= 0 ? "\"" + f.Replace("\"", "\"\"") + "\"" : f)) + "\n";

static List<List<string>> ReadRows() => ParseCsv(File.ReadAllText(Db, new UTF8Encoding(false)));
static string Fld(List<string> r, int i) => i < r.Count ? r[i] : "";

void Out(string s) => stdout.Write(s);

void PrintRecord(List<string> r) =>
    Out($"\nDate: {Fld(r, 3)}\nTag: {Fld(r, 1)}\nDesc: {Fld(r, 0)}\nFields: {Fld(r, 2)}\n");

// ---- commands ----
void DoAdd(Args a)
{
    // a Python dict: a repeated key keeps its first place and takes the last value
    var keys = new List<string>();
    var d = new Dictionary<string, string>();
    foreach (var (k, v) in a.Fields) { if (!d.ContainsKey(k)) keys.Add(k); d[k] = v; }
    string fields = "{" + string.Join(", ", keys.Select(k => $"'{k}': '{d[k]}'")) + "}";
    File.AppendAllText(Db, CsvLine(new[] { a.Desc, a.Tag, fields, a.Date }), new UTF8Encoding(false));
    Out("Added record to simdb.csv\n");
}

void DoRemove(Args a)
{
    if (a.Desc == "") { Out("Error: -d (description) is required to identify the record to remove.\n"); return; }
    if (!File.Exists(Db)) { Out("Database not found.\n"); return; }
    File.WriteAllText(Db, string.Concat(ReadRows().Where(r => r[0] != a.Desc).Select(r => CsvLine(r))), new UTF8Encoding(false));
    Out($"Removed records matching \"{a.Desc}\"\n");
}

void DoPl()
{
    if (!File.Exists(Db)) { Out("Database empty or not found.\n"); return; }
    var rows = ReadRows();
    if (rows.Count > 0) PrintRecord(rows[^1]); else Out("No records found.\n");
}

void DoPt(Args a)
{
    if (a.Tag == "") { Out("Error: -t (tag) is required for this command.\n"); return; }
    if (!File.Exists(Db)) { Out("Database not found.\n"); return; }
    foreach (var r in ReadRows()) if (r.Count > 1 && r[1] == a.Tag) PrintRecord(r);
}

void DoPa()
{
    if (!File.Exists(Db)) { Out("Database not found.\n"); return; }
    var recs = ReadRows().Where(r => r.Count >= 4).ToList();
    if (recs.Count == 0) { Out("No records to display.\n"); return; }
    foreach (var r in recs.OrderBy(r => r[3], StringComparer.Ordinal)) PrintRecord(r); // OrderBy is stable
}

// returns false when the session should end
bool RunLogic(Args a)
{
    switch (a.Command)
    {
        case "exit": Out("Exiting...\n"); return false;
        case "add":
            if (a.Date == "") a.Date = DateTime.UtcNow.ToString("yyyy-MM-dd'T'HH:mm:ss.ffffff") + "+00:00";
            DoAdd(a); break;
        case "remove": DoRemove(a); break;
        case "pl": DoPl(); break;
        case "pt": DoPt(a); break;
        case "pa": DoPa(); break;
    }
    return true;
}

static Args? ParseArgs(List<string> t)
{
    var a = new Args();
    bool have = false;
    for (int i = 0; i < t.Count; i++)
    {
        string s = t[i];
        switch (s)
        {
            case "-d": case "--description": if (i + 1 >= t.Count) return null; a.Desc = t[++i]; break;
            case "-t": case "--tag": if (i + 1 >= t.Count) return null; a.Tag = t[++i]; break;
            case "-D": case "--date": if (i + 1 >= t.Count) return null; a.Date = t[++i]; break;
            case "-f": case "--field":
                if (i + 2 >= t.Count) return null;
                a.Fields.Add((t[i + 1], t[i + 2]));
                i += 2; break;
            case "-i": case "--interactive": a.Interactive = true; break;
            case "add": case "remove": case "pl": case "pt": case "pa": case "exit":
                if (have) return null;
                a.Command = s; have = true; break;
            default: return null;
        }
    }
    return a;
}

// shlex.split: whitespace, 'single' and "double" quotes
static List<string> Shlex(string s)
{
    var res = new List<string>();
    var cur = new StringBuilder();
    bool inTok = false;
    char q = '\0';
    foreach (char c in s)
    {
        if (q != '\0') { if (c == q) q = '\0'; else cur.Append(c); }
        else if (c == '\'' || c == '"') { q = c; inTok = true; }
        else if (c == ' ' || c == '\t') { if (inTok) { res.Add(cur.ToString()); cur.Clear(); inTok = false; } }
        else { cur.Append(c); inTok = true; }
    }
    if (inTok) res.Add(cur.ToString());
    return res;
}

void StartInteractive()
{
    Out("--- SimDB Interactive Mode (Type 'exit' to quit) ---\n");
    while (true)
    {
        Out("\nsimdb> ");
        stdout.Flush();
        var line = Console.In.ReadLine();
        if (line == null) break;
        line = line.Trim();
        if (line == "") continue;
        var a = ParseArgs(Shlex(line));
        if (a == null) { Console.Error.WriteLine("simdb: invalid arguments"); continue; }
        if (!RunLogic(a)) break;
    }
}

static void RemoveWork()
{
    for (int i = 0; i < 50; i++)
    {
        try { if (Directory.Exists(Work)) Directory.Delete(Work, true); } catch (Exception) { }
        bool there;
        try { there = Directory.Exists(Work); } catch (Exception) { there = true; }
        if (!there) return;
        Thread.Sleep(20);
    }
    if (Directory.Exists(Work)) Directory.Delete(Work, true);
}

class Args
{
    public string Command = "pa", Desc = "", Tag = "", Date = "";
    public List<(string, string)> Fields = new();
    public bool Interactive;
}
