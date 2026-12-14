// Rosetta Code: Tree datastructures - https://rosettacode.org/wiki/Tree_datastructures
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
package main

import (
    "fmt"
    "reflect"
    "strings"
)

type nNode struct {
    name     string
    children []nNode
}

type iNode struct {
    level int
    name  string
}

// Python repr of the nest form: ('name', [child, ...])
func reprNest(n nNode) string {
    return "('" + n.name + "', " + reprList(n.children) + ")"
}

func reprList(cs []nNode) string {
    parts := make([]string, len(cs))
    for i, c := range cs {
        parts[i] = reprNest(c)
    }
    return "[" + strings.Join(parts, ", ") + "]"
}

// pprint with width 25: break what does not fit
func ppNest(n nNode, indent, allow int) string {
    r := reprNest(n)
    if len(r) <= 25-indent-allow {
        return r
    }
    return "('" + n.name + "',\n" + strings.Repeat(" ", indent+1) + ppList(n.children, indent+1, allow+1) + ")"
}

func ppList(cs []nNode, indent, allow int) string {
    r := reprList(cs)
    if len(r) <= 25-indent-allow {
        return r
    }
    parts := make([]string, len(cs))
    for i, c := range cs {
        a := 1
        if i == len(cs)-1 {
            a = allow + 1
        }
        parts[i] = ppNest(c, indent+1, a)
    }
    return "[" + strings.Join(parts, ",\n"+strings.Repeat(" ", indent+1)) + "]"
}

func toNest(iNodes []iNode, start, level int, n *nNode) {
    if level == 0 {
        n.name = iNodes[0].name
    }
    for i := start + 1; i < len(iNodes); i++ {
        if iNodes[i].level == level+1 {
            c := nNode{iNodes[i].name, nil}
            toNest(iNodes, i, level+1, &c)
            n.children = append(n.children, c)
        } else if iNodes[i].level <= level {
            return
        }
    }
}

func printIndent(iNodes []iNode) {
    items := make([]string, len(iNodes))
    for i, n := range iNodes {
        items[i] = fmt.Sprintf("(%d, '%s')", n.level, n.name)
    }
    r := "[" + strings.Join(items, ", ") + "]"
    if len(r) <= 25 {
        fmt.Println(r)
        return
    }
    fmt.Println("[" + strings.Join(items, ",\n ") + "]")
}

func toIndent(n nNode, level int, iNodes *[]iNode) {
    *iNodes = append(*iNodes, iNode{level, n.name})
    for _, c := range n.children {
        toIndent(c, level+1, iNodes)
    }
}

func main() {
    n1 := nNode{"RosettaCode", nil}
    n2 := nNode{"rocks", []nNode{{"code", nil}, {"comparison", nil}, {"wiki", nil}}}
    n3 := nNode{"mocks", []nNode{{"trolling", nil}}}
    n1.children = append(n1.children, n2, n3)

    fmt.Println("Start Nest format:")
    fmt.Println(ppNest(n1, 0, 0))

    var iNodes []iNode
    toIndent(n1, 0, &iNodes)
    fmt.Println("\n... To Indent format:")
    printIndent(iNodes)

    var n nNode
    toNest(iNodes, 0, 0, &n)
    fmt.Println("\n... To Nest format:")
    fmt.Println(ppNest(n, 0, 0))

    if !reflect.DeepEqual(n1, n) {
        fmt.Println("Whoops round-trip issues")
    }
}
