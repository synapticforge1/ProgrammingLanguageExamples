// Rosetta Code: CSV to HTML translation - https://rosettacode.org/wiki/CSV_to_HTML_translation
// Adapted from the Rosetta Code JavaScript solution (GFDL 1.3), updated for the shared test data (header row in THEAD, indented output). See ATTRIBUTION.md.
var csv = "Character,Speech\n" +
      "The multitude,The messiah! Show us the messiah!\n" +
      "Brians mother,<angry>Now you listen here! He's not the messiah; he's a very naughty boy! Now go away!</angry>\n" +
      "The multitude,Who are you?\n" +
      "Brians mother,I'm his mother; that's who!\n" +
      "The multitude,Behold his mother! Behold his mother!";

function row(tag, line) {
    return '    <TR>\n' + line.split(',').map(function(cell) {
        return '      <' + tag + '>' + cell + '</' + tag + '>\n';
    }).join('') + '    </TR>';
}

var lines = csv.replace(/&/g, '&amp;')
    .replace(/</g, '&lt;')
    .replace(/>/g, '&gt;')
    .split(/[\n\r]/);

console.log('<TABLE border="1" summary="csv2html extra program output">\n  <THEAD bgcolor="yellow">\n' +
            row('TH', lines[0]) + '\n  </THEAD>\n  <TBODY bgcolor="orange">\n' +
            lines.slice(1).map(function(l) { return row('TD', l); }).join('\n') +
            '\n  </TBODY>\n</TABLE>');
