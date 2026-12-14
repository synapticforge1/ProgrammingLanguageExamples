// Rosetta Code: Tree from nesting levels - https://rosettacode.org/wiki/Tree_from_nesting_levels
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Python's pprint (width 9) is reproduced by format().
package main

import (
	"fmt"
	"strconv"
	"strings"
)

type any = interface{}

func toTree(list []int, index, depth int) (int, []any) {
	var soFar []any
	for index < len(list) {
		t := list[index]
		if t == depth {
			soFar = append(soFar, t)
		} else if t > depth {
			var deeper []any
			index, deeper = toTree(list, index, depth+1)
			soFar = append(soFar, deeper)
		} else {
			index = index - 1
			break
		}
		index = index + 1
	}
	if depth > 1 {
		return index, soFar
	}
	return -1, soFar
}

// repr gives the one-line text of an int or a nested list, as Python prints it.
func repr(v any) string {
	if n, ok := v.(int); ok {
		return strconv.Itoa(n)
	}
	parts := []string{}
	for _, e := range v.([]any) {
		parts = append(parts, repr(e))
	}
	return "[" + strings.Join(parts, ", ") + "]"
}

// format is pprint's _format with width 9.
func format(v any, indent, allow int, sb *strings.Builder) {
	r := repr(v)
	list, isList := v.([]any)
	if !isList || len(list) == 0 || len(r) <= 9-indent-allow {
		sb.WriteString(r)
		return
	}
	sb.WriteString("[")
	for i, e := range list {
		if i > 0 {
			sb.WriteString(",\n" + strings.Repeat(" ", indent+1))
		}
		a := 1
		if i == len(list)-1 {
			a = allow + 1
		}
		format(e, indent+1, a, sb)
	}
	sb.WriteString("]")
}

func main() {
	tests := [][]int{
		{},
		{1, 2, 4},
		{3, 1, 3, 1},
		{1, 2, 3, 1},
		{3, 2, 1, 3},
		{3, 3, 3, 1, 1, 3, 3, 3},
	}
	for _, test := range tests {
		_, nest := toTree(test, 0, 1)
		flat := []any{}
		for _, n := range test {
			flat = append(flat, n)
		}
		fmt.Printf("%s NESTS TO: %s\n", repr(flat), repr(nest))
		var sb strings.Builder
		format(nest, 0, 0, &sb)
		fmt.Printf(" OR %s\n\n", strings.ReplaceAll(sb.String(), "\n", "\n    "))
	}
}
