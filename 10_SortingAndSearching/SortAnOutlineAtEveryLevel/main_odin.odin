// Rosetta Code: Sort an outline at every level - https://rosettacode.org/wiki/Sort_an_outline_at_every_level
// Transliterated from main_go.go (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"
import "core:strings"

Node :: struct {
	text:   string,
	level:  int,
	parent: int,
}

Outline :: struct {
	nodes:  [dynamic]Node,
	indent: string,
	error:  string,
}

// like the Python split_line: all-blank lines give (line, " ")
split_line :: proc(line: string) -> (string, string) {
	for i in 0 ..< len(line) {
		if line[i] != ' ' && line[i] != '\t' {
			return line[:i], line[i:]
		}
	}
	return line, " "
}

parse :: proc(text: string) -> Outline {
	o := Outline{indent = "    "}
	lines := strings.split(text, "\n")
	for l in lines {
		blank, _ := split_line(l)
		if len(blank) > 0 {
			o.indent = blank
			break
		}
	}
	if strings.contains_rune(o.indent, ' ') && strings.contains_rune(o.indent, '\t') {
		o.error = "Mixed tabs and spaces are not allowed"
		return o
	}
	append(&o.nodes, Node{"", 0, -1})
	parent, prev := 0, 0
	for l, i in lines {
		blank, content := split_line(l)
		cur := len(blank) / len(o.indent)
		if cur * len(o.indent) != len(blank) {
			o.error = fmt.aprintf("Invalid indentation on line %d", i)
			return o
		}
		if cur > prev {
			parent = i
		} else if cur < prev {
			parent = -1
			for k := len(o.nodes) - 1; k >= 0; k -= 1 {
				if o.nodes[k].level == cur {
					parent = k
					break
				}
			}
		}
		prev = cur
		append(&o.nodes, Node{content, cur + 1, parent})
	}
	return o
}

// mode: 0 as given, 1 ascending, 2 descending
render :: proc(o: ^Outline, n: int, mode: int, sb: ^strings.Builder) {
	for _ in 0 ..< o.nodes[n].level {
		strings.write_string(sb, o.indent)
	}
	strings.write_string(sb, o.nodes[n].text)
	strings.write_byte(sb, '\n')
	kids: [dynamic]int
	for c, i in o.nodes {
		if c.parent == n {
			append(&kids, i)
		}
	}
	// insertion sort keeps equal keys in their original order
	if mode != 0 {
		for i in 1 ..< len(kids) {
			j := i
			for j > 0 {
				a := o.nodes[kids[j - 1]].text
				b := o.nodes[kids[j]].text
				out_of_order := a > b if mode == 1 else a < b
				if !out_of_order {
					break
				}
				kids[j - 1], kids[j] = kids[j], kids[j - 1]
				j -= 1
			}
		}
	}
	for k in kids {
		render(o, k, mode, sb)
	}
}

str :: proc(o: ^Outline, mode: int) -> string {
	sb: strings.Builder
	render(o, 0, mode, &sb)
	return strings.to_string(sb)
}

main :: proc() {
	spaces := parse("\nzeta\n    beta\n    gamma\n        lambda\n        kappa\n        mu\n    delta\nalpha\n    theta\n    iota\n    epsilon")
	tabs := parse("\nzeta\n\tgamma\n\t\tmu\n\t\tlambda\n\t\tkappa\n\tdelta\n\tbeta\nalpha\n\ttheta\n\tiota\n\tepsilon")
	fmt.printf("Given the text containing spaces: %s\n", str(&spaces, 0))
	fmt.printf("The ascending sorted text is: %s\n", str(&spaces, 1))
	fmt.printf("The descending sorted text is: %s\n", str(&spaces, 2))
	fmt.printf("Given the text containing tabs: %s\n", str(&tabs, 0))
	fmt.printf("The ascending sorted text is: %s\n", str(&tabs, 1))
	fmt.printf("The descending sorted text is: %s\n", str(&tabs, 2))

	fmt.println("Trying to parse the first bad outline:")
	bad1 := parse("\nalpha\n    epsilon\n\tiota\n    theta\nzeta\n    beta\n    delta\n    gamma\n    \tkappa\n        lambda\n        mu")
	if len(bad1.error) > 0 {
		fmt.println(strings.concatenate({"Error: ", bad1.error}))
	}
	fmt.println("Trying to parse the second bad outline:")
	bad2 := parse("\nzeta\n    beta\n   gamma\n        lambda\n         kappa\n        mu\n    delta\nalpha\n    theta\n    iota\n    epsilon")
	if len(bad2.error) > 0 {
		fmt.println(strings.concatenate({"Error: ", bad2.error}))
	}
}
