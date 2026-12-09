// Rosetta Code: Sort an outline at every level - https://rosettacode.org/wiki/Sort_an_outline_at_every_level
// Transliterated from main_py.py (Rosetta Code has no V (Vlang) solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
struct Node {
	text   string
	level  int
	parent int
}

struct Outline {
mut:
	nodes  []Node
	indent string = '    '
}

// like the Python split_line: all-blank lines give (line, " ")
fn split_line(line string) (string, string) {
	for i, c in line {
		if c != ` ` && c != `\t` {
			return line[..i], line[i..]
		}
	}
	return line, ' '
}

fn parse(text string) !Outline {
	mut o := Outline{}
	lines := text.split('\n')
	for l in lines {
		blank, _ := split_line(l)
		if blank.len > 0 {
			o.indent = blank
			break
		}
	}
	if o.indent.contains(' ') && o.indent.contains('\t') {
		return error('Mixed tabs and spaces are not allowed')
	}
	o.nodes << Node{'', 0, -1}
	mut parent := 0
	mut prev := 0
	for i, l in lines {
		blank, content := split_line(l)
		cur := blank.len / o.indent.len
		if cur * o.indent.len != blank.len {
			return error('Invalid indentation on line ${i}')
		}
		if cur > prev {
			parent = i
		} else if cur < prev {
			parent = -1
			for k := o.nodes.len - 1; k >= 0; k-- {
				if o.nodes[k].level == cur {
					parent = k
					break
				}
			}
		}
		prev = cur
		o.nodes << Node{content, cur + 1, parent}
	}
	return o
}

// mode: 0 as given, 1 ascending, 2 descending
fn (o Outline) render(n int, mode int, mut sb []string) {
	sb << o.indent.repeat(o.nodes[n].level) + o.nodes[n].text + '\n'
	mut kids := []int{}
	for i, c in o.nodes {
		if c.parent == n {
			kids << i
		}
	}
	if mode == 1 {
		kids.sort_with_compare(fn [o] (a &int, b &int) int {
			return if o.nodes[*a].text < o.nodes[*b].text { -1 } else if o.nodes[*a].text > o.nodes[*b].text { 1 } else { 0 }
		})
	}
	if mode == 2 {
		kids.sort_with_compare(fn [o] (a &int, b &int) int {
			return if o.nodes[*a].text > o.nodes[*b].text { -1 } else if o.nodes[*a].text < o.nodes[*b].text { 1 } else { 0 }
		})
	}
	for k in kids {
		o.render(k, mode, mut sb)
	}
}

fn (o Outline) text_of(mode int) string {
	mut sb := []string{}
	o.render(0, mode, mut sb)
	return sb.join('')
}

fn main() {
	spaces := parse('\nzeta\n    beta\n    gamma\n        lambda\n        kappa\n        mu\n    delta\nalpha\n    theta\n    iota\n    epsilon')!
	tabs := parse('\nzeta\n\tgamma\n\t\tmu\n\t\tlambda\n\t\tkappa\n\tdelta\n\tbeta\nalpha\n\ttheta\n\tiota\n\tepsilon')!
	println('Given the text containing spaces: ${spaces.text_of(0)}')
	println('The ascending sorted text is: ${spaces.text_of(1)}')
	println('The descending sorted text is: ${spaces.text_of(2)}')
	println('Given the text containing tabs: ${tabs.text_of(0)}')
	println('The ascending sorted text is: ${tabs.text_of(1)}')
	println('The descending sorted text is: ${tabs.text_of(2)}')

	println('Trying to parse the first bad outline:')
	parse('\nalpha\n    epsilon\n\tiota\n    theta\nzeta\n    beta\n    delta\n    gamma\n    \tkappa\n        lambda\n        mu') or {
		println('Error: ${err.msg()}')
	}
	println('Trying to parse the second bad outline:')
	parse('\nzeta\n    beta\n   gamma\n        lambda\n         kappa\n        mu\n    delta\nalpha\n    theta\n    iota\n    epsilon') or {
		println('Error: ${err.msg()}')
	}
}
