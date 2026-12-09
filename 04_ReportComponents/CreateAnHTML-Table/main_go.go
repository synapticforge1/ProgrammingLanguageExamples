// Rosetta Code: Create an HTML table - https://rosettacode.org/wiki/Create_an_HTML_table
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
package main

import (
    "fmt"
    "html/template"
    "os"
)

type row struct {
    X, Y, Z int
}

var tmpl = `<table>
<tr><th></th><th>X</th><th>Y</th><th>Z</th></tr>
{{range $ix, $row := .}}<tr><td style="font-weight: bold;">{{inc $ix}}</td><td>{{$row.X}}</td><td>{{$row.Y}}</td><td>{{$row.Z}}</td></tr>
{{end}}</table>
`

func main() {
    // create template
    ct := template.Must(template.New("").Funcs(template.FuncMap{"inc": func(i int) int { return i + 1 }}).Parse(tmpl))

    // the random numbers are replaced by one fixed table
    data := []row{
        {4821, 7305, 1962}, {9140, 2577, 6038}, {3316, 8891, 5724},
        {7059, 1483, 9276}, {2648, 6512, 3897},
    }

    // apply template to data
    if err := ct.Execute(os.Stdout, data); err != nil {
        fmt.Println(err)
    }
}
