// Rosetta Code: Call an object method - https://rosettacode.org/wiki/Call_an_object_method
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
package main

import "fmt"

type MyClass struct{}

// method on the pointer to the type; can be called on pointers
func (self *MyClass) InstanceMethod(s string) {
	fmt.Println(s)
}

// Go has no static methods: an ordinary function plays that part
func StaticMethod(s string) {
	fmt.Println(s)
}

func main() {
	var myValue MyClass
	// pointer method called on an addressable value: (&myValue).InstanceMethod(...)
	myValue.InstanceMethod("Hello instance world!")
	StaticMethod("Hello static world!")
}
