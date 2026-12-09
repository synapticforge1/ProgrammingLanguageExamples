// Rosetta Code: CSV to HTML translation - https://rosettacode.org/wiki/CSV_to_HTML_translation
// Transliterated from main_go.go (Rosetta Code has no V solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const csv = "Character,Speech
The multitude,The messiah! Show us the messiah!
Brians mother,<angry>Now you listen here! He's not the messiah; he's a very naughty boy! Now go away!</angry>
The multitude,Who are you?
Brians mother,I'm his mother; that's who!
The multitude,Behold his mother! Behold his mother!"

fn escape(s string) string {
	return s.replace('&', '&amp;').replace('<', '&lt;').replace('>', '&gt;')
}

fn csv_to_html(text string) string {
	mut out := '<TABLE border="1" summary="csv2html extra program output">\n  <THEAD bgcolor="yellow">\n'
	for i, line in text.split('\n') {
		tag := if i == 0 { 'TH' } else { 'TD' }
		if i == 1 {
			out += '  </THEAD>\n  <TBODY bgcolor="orange">\n'
		}
		out += '    <TR>\n'
		for cell in line.split(',') {
			out += '      <${tag}>${escape(cell)}</${tag}>\n'
		}
		out += '    </TR>\n'
	}
	return out + '  </TBODY>\n</TABLE>\n'
}

fn main() {
	print(csv_to_html(csv))
}
