// Rosetta Code: Send an unknown method call - https://rosettacode.org/wiki/Send_an_unknown_method_call
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared test data (Foo takes 5). See ATTRIBUTION.md.
package main

import (
    "fmt"
    "reflect"
)

type example struct{}

// the method must be exported to be accessed through reflection.
func (example) Foo(x int) int {
    return 42 + x
}

func main() {
    // create an object with a method
    var e example
    // get the method by name
    m := reflect.ValueOf(e).MethodByName("Foo")
    // call the method with one argument
    r := m.Call([]reflect.Value{reflect.ValueOf(5)})
    // interpret first return value as int
    fmt.Println(r[0].Int()) // => 47
}
