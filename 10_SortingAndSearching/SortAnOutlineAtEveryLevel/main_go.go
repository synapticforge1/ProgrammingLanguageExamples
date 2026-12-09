// Rosetta Code: Sort an outline at every level - https://rosettacode.org/wiki/Sort_an_outline_at_every_level
// Transliterated from main_py.py: the Rosetta Code Go solution repairs bad indentation and sorts path-joined strings (no outline tree, no parse errors, no root line), so it cannot produce the shared output that raises errors on bad outlines. Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import (
	"fmt"
	"sort"
	"strings"
)

type node struct {
	text          string
	level, parent int
}

type outline struct {
	nodes  []node
	indent string
}

// like the Python split_line: all-blank lines give (line, " ")
func splitLine(line string) (string, string) {
	i := strings.IndexFunc(line, func(r rune) bool { return r != ' ' && r != '\t' })
	if i < 0 {
		return line, " "
	}
	return line[:i], line[i:]
}

func parse(text string) (*outline, error) {
	lines := strings.Split(text, "\n")
	o := &outline{indent: "    "}
	for _, l := range lines {
		if blank, _ := splitLine(l); blank != "" {
			o.indent = blank
			break
		}
	}
	if strings.Contains(o.indent, " ") && strings.Contains(o.indent, "\t") {
		return nil, fmt.Errorf("Mixed tabs and spaces are not allowed")
	}
	o.nodes = []node{{"", 0, -1}}
	parent, prev := 0, 0
	for i, l := range lines {
		blank, content := splitLine(l)
		cur := len(blank) / len(o.indent)
		if cur*len(o.indent) != len(blank) {
			return nil, fmt.Errorf("Invalid indentation on line %d", i)
		}
		if cur > prev {
			parent = i
		} else if cur < prev {
			parent = -1
			for k := len(o.nodes) - 1; k >= 0; k-- {
				if o.nodes[k].level == cur {
					parent = k
					break
				}
			}
		}
		prev = cur
		o.nodes = append(o.nodes, node{content, cur + 1, parent})
	}
	return o, nil
}

// mode: 0 as given, 1 ascending, 2 descending
func (o *outline) render(n, mode int, sb *strings.Builder) {
	sb.WriteString(strings.Repeat(o.indent, o.nodes[n].level))
	sb.WriteString(o.nodes[n].text + "\n")
	var kids []int
	for i, c := range o.nodes {
		if c.parent == n {
			kids = append(kids, i)
		}
	}
	switch mode {
	case 1:
		sort.SliceStable(kids, func(a, b int) bool { return o.nodes[kids[a]].text < o.nodes[kids[b]].text })
	case 2:
		sort.SliceStable(kids, func(a, b int) bool { return o.nodes[kids[a]].text > o.nodes[kids[b]].text })
	}
	for _, k := range kids {
		o.render(k, mode, sb)
	}
}

func (o *outline) str(mode int) string {
	var sb strings.Builder
	o.render(0, mode, &sb)
	return sb.String()
}

func main() {
	spaces, _ := parse("\nzeta\n    beta\n    gamma\n        lambda\n        kappa\n        mu\n    delta\nalpha\n    theta\n    iota\n    epsilon")
	tabs, _ := parse("\nzeta\n\tgamma\n\t\tmu\n\t\tlambda\n\t\tkappa\n\tdelta\n\tbeta\nalpha\n\ttheta\n\tiota\n\tepsilon")
	fmt.Printf("Given the text containing spaces: %s\n", spaces.str(0))
	fmt.Printf("The ascending sorted text is: %s\n", spaces.str(1))
	fmt.Printf("The descending sorted text is: %s\n", spaces.str(2))
	fmt.Printf("Given the text containing tabs: %s\n", tabs.str(0))
	fmt.Printf("The ascending sorted text is: %s\n", tabs.str(1))
	fmt.Printf("The descending sorted text is: %s\n", tabs.str(2))

	fmt.Println("Trying to parse the first bad outline:")
	if _, err := parse("\nalpha\n    epsilon\n\tiota\n    theta\nzeta\n    beta\n    delta\n    gamma\n    \tkappa\n        lambda\n        mu"); err != nil {
		fmt.Println("Error: " + err.Error())
	}
	fmt.Println("Trying to parse the second bad outline:")
	if _, err := parse("\nzeta\n    beta\n   gamma\n        lambda\n         kappa\n        mu\n    delta\nalpha\n    theta\n    iota\n    epsilon"); err != nil {
		fmt.Println("Error: " + err.Error())
	}
}
