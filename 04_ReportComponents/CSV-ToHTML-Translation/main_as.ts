// Rosetta Code: CSV to HTML translation - https://rosettacode.org/wiki/CSV_to_HTML_translation
// Transliterated from main_ts.ts (Rosetta Code has no AssemblyScript solution); the CSV and HTML are handled by hand, as AssemblyScript has no npm packages. Task text: GFDL 1.3. See ATTRIBUTION.md.
function escape(s: string): string {
  return s.replaceAll("&", "&amp;").replaceAll("<", "&lt;").replaceAll(">", "&gt;");
}

function csvToHtml(csv: string): string {
  let out = "<TABLE border=\"1\" summary=\"csv2html extra program output\">\n  <THEAD bgcolor=\"yellow\">\n";
  const lines = csv.split("\n");
  for (let n = 0; n < lines.length; n++) {
    const tag = n == 0 ? "TH" : "TD";
    if (n == 1) out += "  </THEAD>\n  <TBODY bgcolor=\"orange\">\n";
    out += "    <TR>\n";
    const cells = lines[n].split(",");
    for (let i = 0; i < cells.length; i++) {
      out += "      <" + tag + ">" + escape(cells[i]) + "</" + tag + ">\n";
    }
    out += "    </TR>\n";
  }
  return out + "  </TBODY>\n</TABLE>\n";
}

const csv = "Character,Speech\n"
  + "The multitude,The messiah! Show us the messiah!\n"
  + "Brians mother,<angry>Now you listen here! He's not the messiah; he's a very naughty boy! Now go away!</angry>\n"
  + "The multitude,Who are you?\n"
  + "Brians mother,I'm his mother; that's who!\n"
  + "The multitude,Behold his mother! Behold his mother!";
process.stdout.write(csvToHtml(csv));
