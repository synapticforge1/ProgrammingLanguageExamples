// Rosetta Code: JSON - https://rosettacode.org/wiki/JSON
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
package main

import "encoding/json"
import "fmt"

func main() {
    sample := map[string]interface{}{
        "blue":  []interface{}{1, 2},
        "ocean": "water",
    }
    json_string, err := json.Marshal(sample)
    if err == nil {
        fmt.Println(string(json_string))
    } else {
        fmt.Println(err)
    }

    var data map[string]interface{}
    err = json.Unmarshal([]byte(`{"foo":1, "bar":[10, "apples"]}`), &data)
    if err == nil {
        fmt.Printf("foo = %v\n", data["foo"])
        bar, _ := json.Marshal(data["bar"])
        fmt.Printf("bar = %s\n", bar)
    } else {
        fmt.Println(err)
    }
}
