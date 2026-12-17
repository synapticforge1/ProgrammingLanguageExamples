# Rosetta Code: CSV to HTML translation - https://rosettacode.org/wiki/CSV_to_HTML_translation
# Transliterated from main_ts.ts (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
let csv = "Character,Speech
The multitude,The messiah! Show us the messiah!
Brians mother,<angry>Now you listen here! He's not the messiah; he's a very naughty boy! Now go away!</angry>
The multitude,Who are you?
Brians mother,I'm his mother; that's who!
The multitude,Behold his mother! Behold his mother!"

def row [tag: string, line: string] {
    let cells = ($line | split row "," | each {|cell| $"      <($tag)>($cell)</($tag)>\n" } | str join)
    $"    <TR>\n($cells)    </TR>"
}

let lines = ($csv | str replace --all "&" "&amp;" | str replace --all "<" "&lt;" | str replace --all ">" "&gt;" | lines)
let head = (row "TH" ($lines | first))
let body = ($lines | skip 1 | each {|l| row "TD" $l } | str join "\n")
print $"<TABLE border=\"1\" summary=\"csv2html extra program output\">\n  <THEAD bgcolor=\"yellow\">\n($head)\n  </THEAD>\n  <TBODY bgcolor=\"orange\">\n($body)\n  </TBODY>\n</TABLE>"
