// Rosetta Code: Respond to an unknown method call - https://rosettacode.org/wiki/Respond_to_an_unknown_method_call
// Adapted from the Rosetta Code Go solution (GFDL 1.3), updated for the shared test data. Go has no method-missing hook, so (as in the RC code) a method is looked up by name with reflect and an unknown name is handled by the program. See ATTRIBUTION.md.
package main

import (
	"fmt"
	"reflect"
	"strings"
)

type example struct{}

func (example) Foo() { fmt.Println("this is foo") }
func (example) Bar() { fmt.Println("this is bar") }

// a method to call another method by name
func (e example) CallMethod(n string, args ...string) {
	exported := strings.ToUpper(n[:1]) + n[1:]
	if m := reflect.ValueOf(e).MethodByName(exported); m.IsValid() {
		// it's known.  call it.
		m.Call(nil)
		return
	}
	// otherwise it's unknown.  handle as needed.
	fmt.Println("tried to handle unknown method", n)
	if len(args) != 0 {
		comma := ""
		if len(args) == 1 {
			comma = ","
		}
		fmt.Printf("it had arguments: ('%s'%s)\n", strings.Join(args, "', '"), comma)
	}
}

func main() {
	var e example
	e.CallMethod("foo")
	e.CallMethod("bar")
	e.CallMethod("grill")
	e.CallMethod("ding", "dong")
}
