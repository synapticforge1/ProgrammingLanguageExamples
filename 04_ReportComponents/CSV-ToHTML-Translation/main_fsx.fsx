// Rosetta Code: CSV to HTML translation - https://rosettacode.org/wiki/CSV_to_HTML_translation
// Transliterated from main_cs.cs (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
open System.Text

let escape (s: string) = s.Replace("&", "&amp;").Replace("<", "&lt;").Replace(">", "&gt;")

let csvToHtml (csv: string) =
    let sb = StringBuilder("<TABLE border=\"1\" summary=\"csv2html extra program output\">\n  <THEAD bgcolor=\"yellow\">\n")
    let lines = csv.Split('\n')
    for n in 0 .. lines.Length - 1 do
        let tag = if n = 0 then "TH" else "TD"
        if n = 1 then sb.Append("  </THEAD>\n  <TBODY bgcolor=\"orange\">\n") |> ignore
        sb.Append("    <TR>\n") |> ignore
        for cell in lines.[n].Split(',') do
            sb.Append("      <" + tag + ">" + escape cell + "</" + tag + ">\n") |> ignore
        sb.Append("    </TR>\n") |> ignore
    sb.Append("  </TBODY>\n</TABLE>\n").ToString()

let csv =
    "Character,Speech\n"
    + "The multitude,The messiah! Show us the messiah!\n"
    + "Brians mother,<angry>Now you listen here! He's not the messiah; he's a very naughty boy! Now go away!</angry>\n"
    + "The multitude,Who are you?\n"
    + "Brians mother,I'm his mother; that's who!\n"
    + "The multitude,Behold his mother! Behold his mother!"
System.Console.Out.Write(csvToHtml csv)
