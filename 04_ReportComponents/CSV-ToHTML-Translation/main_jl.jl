# Rosetta Code: CSV to HTML translation - https://rosettacode.org/wiki/CSV_to_HTML_translation
# Adapted from the Rosetta Code Julia solution (GFDL 1.3), updated for the shared test data (fixed string instead of a CSV package and input file, escaping, header row in THEAD, indented output). See ATTRIBUTION.md.
csvtext = """Character,Speech
The multitude,The messiah! Show us the messiah!
Brians mother,<angry>Now you listen here! He's not the messiah; he's a very naughty boy! Now go away!</angry>
The multitude,Who are you?
Brians mother,I'm his mother; that's who!
The multitude,Behold his mother! Behold his mother!
"""

escape_html(s) = replace(s, "&" => "&amp;", "<" => "&lt;", ">" => "&gt;")

function csv2html(txt)
    str = "<TABLE border=\"1\" summary=\"csv2html extra program output\">\n  <THEAD bgcolor=\"yellow\">\n"
    for (i, line) in enumerate(split(strip(txt), '\n'))
        tag = i == 1 ? "TH" : "TD"
        i == 2 && (str *= "  </THEAD>\n  <TBODY bgcolor=\"orange\">\n")
        str *= "    <TR>\n"
        for cell in split(line, ',')
            str *= "      <" * tag * ">" * escape_html(cell) * "</" * tag * ">\n"
        end
        str *= "    </TR>\n"
    end
    str * "  </TBODY>\n</TABLE>\n"
end

print(csv2html(csvtext))
