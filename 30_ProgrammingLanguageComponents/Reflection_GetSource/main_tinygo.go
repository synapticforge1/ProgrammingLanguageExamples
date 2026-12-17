// Rosetta Code: Reflection/Get source - https://rosettacode.org/wiki/Reflection/Get_source
// Transliterated from main_go.go (TinyGo cannot run the Rosetta Code Go solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D73): TinyGo's runtime.FuncForPC keeps no function name, file or line, so this program reads its own source
// file and locates the function's definition line instead.
package main

import (
    "fmt"
    "os"
    "strings"
)

func someFunc() {
    fmt.Println("someFunc called")
}

func main() {
    data, err := os.ReadFile("main_tinygo.go")
    if err != nil {
        fmt.Println("cannot read the source file:", err)
        return
    }
    for i, text := range strings.Split(string(data), "\n") {
        if strings.HasPrefix(text, "func someFunc(") {
            fmt.Println("Name of function :", "main.someFunc")
            fmt.Println("Name of file     :", "main_tinygo.go")
            fmt.Println("Line number      :", i+1)
            return
        }
    }
}
