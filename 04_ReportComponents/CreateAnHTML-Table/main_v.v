// Rosetta Code: Create an HTML table - https://rosettacode.org/wiki/Create_an_HTML_table
// Transliterated from main_py.py (Rosetta Code has no V solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// One fixed table of numbers (rows 1-5, columns X, Y, Z) instead of random values.
const data = [[4821, 7305, 1962], [9140, 2577, 6038], [3316, 8891, 5724],
	[7059, 1483, 9276], [2648, 6512, 3897]]

fn tag(name string, txt string, attr string) string {
	return '<${name}${attr}>${txt}</${name}>'
}

fn main() {
	header := tag('tr', ',X,Y,Z'.split(',').map(tag('th', it, '')).join(''), '') + '\n'
	mut rows := []string{}
	for i in 1 .. 6 {
		cells := data[i - 1].map(tag('td', it.str(), '')).join('')
		rows << tag('tr', tag('td', i.str(), ' style="font-weight: bold;"') + cells, '')
	}
	println(tag('table', '\n' + header + rows.join('\n') + '\n', ''))
}
