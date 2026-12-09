// Rosetta Code: CSV to HTML translation - https://rosettacode.org/wiki/CSV_to_HTML_translation
// Transliterated from main_java.java (Rosetta Code has no C# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
using System.Text;

static string Escape(string s) => s.Replace("&", "&amp;").Replace("<", "&lt;").Replace(">", "&gt;");

static string CsvToHtml(string csv)
{
    var sb = new StringBuilder("<TABLE border=\"1\" summary=\"csv2html extra program output\">\n  <THEAD bgcolor=\"yellow\">\n");
    var lines = csv.Split('\n');
    for (int n = 0; n < lines.Length; n++)
    {
        string tag = n == 0 ? "TH" : "TD";
        if (n == 1) sb.Append("  </THEAD>\n  <TBODY bgcolor=\"orange\">\n");
        sb.Append("    <TR>\n");
        foreach (var cell in lines[n].Split(','))
            sb.Append($"      <{tag}>{Escape(cell)}</{tag}>\n");
        sb.Append("    </TR>\n");
    }
    return sb.Append("  </TBODY>\n</TABLE>\n").ToString();
}

string csv = "Character,Speech\n"
    + "The multitude,The messiah! Show us the messiah!\n"
    + "Brians mother,<angry>Now you listen here! He's not the messiah; he's a very naughty boy! Now go away!</angry>\n"
    + "The multitude,Who are you?\n"
    + "Brians mother,I'm his mother; that's who!\n"
    + "The multitude,Behold his mother! Behold his mother!";
Console.Write(CsvToHtml(csv));
