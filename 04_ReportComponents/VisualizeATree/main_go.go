// Rosetta Code: Visualize a tree - https://rosettacode.org/wiki/Visualize_a_tree
// Adapted from the Rosetta Code Go solution (GFDL 1.3): its Node type and recursive printer now give the shared pprint layout of the shared test data. See ATTRIBUTION.md.
package main

import (
	"fmt"
	"strings"
)

type Node struct {
	Value    int
	Children []*Node // nil for a leaf
}

func l(v int) *Node          { return &Node{v, nil} }
func t(kids ...*Node) *Node { return &Node{0, kids} }

func flat(n *Node) string {
	if n.Children == nil {
		return fmt.Sprint(n.Value)
	}
	parts := []string{}
	for _, c := range n.Children {
		parts = append(parts, flat(c))
	}
	return "(" + strings.Join(parts, ", ") + ")"
}

func vis(n *Node, indent int) string {
	if n.Children == nil {
		return fmt.Sprint(n.Value)
	}
	parts := []string{}
	for _, c := range n.Children {
		parts = append(parts, vis(c, indent+1))
	}
	return "(" + strings.Join(parts, ",\n"+strings.Repeat(" ", indent+1)) + ")"
}

func main() {
	trees := []*Node{
		t(l(1), l(2), l(3), l(4), l(5), l(6), l(7), l(8)),
		t(l(1), t(t(l(2), l(3)), t(l(4), t(l(5), t(t(l(6), l(7)), l(8)))))),
		t(t(t(t(l(1), l(2)), l(3)), l(4)), l(5), l(6), l(7), l(8)),
	}
	for _, tree := range trees {
		fmt.Printf("\nTree %s can be pprint'd as:\n", flat(tree))
		fmt.Println(vis(tree, 0))
	}
}
