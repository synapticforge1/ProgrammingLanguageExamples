// Rosetta Code: Base64 encode data - https://rosettacode.org/wiki/Base64_encode_data
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared test data (reads the saved rsc/favicon.ico instead of fetching it). See ATTRIBUTION.md.
package main

import (
    "encoding/base64"
    "fmt"
    "os"
)

func main() {
    d, err := os.ReadFile("rsc/favicon.ico")
    if err != nil {
        fmt.Println(err)
        return
    }
    fmt.Println(base64.StdEncoding.EncodeToString(d))
}
