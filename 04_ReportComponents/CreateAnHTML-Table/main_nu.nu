# Rosetta Code: Create an HTML table - https://rosettacode.org/wiki/Create_an_HTML_table
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# One fixed table of numbers (rows 1-5, columns X, Y, Z) instead of random values.
let data = [[4821 7305 1962] [9140 2577 6038] [3316 8891 5724] [7059 1483 9276] [2648 6512 3897]]

def tag [name: string, txt: string, attr: string = ""] {
    $"<($name)($attr)>($txt)</($name)>"
}

let header = (tag "tr" (",X,Y,Z" | split row "," | each {|t| tag "th" $t } | str join)) + "\n"
let rows = (1..5 | each {|i|
    let cells = ($data | get ($i - 1) | each {|v| tag "td" ($v | into string) } | str join)
    tag "tr" ((tag "td" ($i | into string) ' style="font-weight: bold;"') + $cells)
} | str join "\n")
print (tag "table" ("\n" + $header + $rows + "\n"))
