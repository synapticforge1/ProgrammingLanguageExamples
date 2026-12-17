// Rosetta Code: Polymorphic copy - https://rosettacode.org/wiki/Polymorphic_copy
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Adapted: the RC interface type, the embedded "base" type and reflect.TypeOf are kept; T, S1 and S2 of the shared
// program replace t, s and r, and a clone method (Go has no inheritance) copies each value behind the interface.
package main

import (
    "fmt"
    "reflect"
)

// interface types provide polymorphism, but not inheritance.
type i interface {
    speak()
    clone() i
    setValue(v string)
}

// "base" type
type T struct {
    myValue string
}

// "derived" types: structs with an anonymous field, so they "inherit" setValue.
type S1 struct {
    T
}

type S2 struct {
    T
}

func (x *T) setValue(v string) { x.myValue = v }

func name(x i) string {
    return reflect.TypeOf(x).Elem().Name()
}

func (x *T) speak()  { fmt.Println(name(x), "Hello", x.myValue) }
func (x *S1) speak() { fmt.Println(name(x), "Meow", x.myValue) }
func (x *S2) speak() { fmt.Println(name(x), "Woof", x.myValue) }

// copying the struct behind the pointer gives a distinct object of the same type.
func (x *T) clone() i  { c := *x; return &c }
func (x *S1) clone() i { c := *x; return &c }
func (x *S2) clone() i { c := *x; return &c }

func main() {
    fmt.Println("creating initial objects of types S1, S2, and T")
    var a i = &S1{T{"I'm a T."}}
    a.setValue("Green")
    a.speak()

    var b i = &S2{T{"I'm a T."}}
    b.setValue("Blue")
    b.speak()

    var u i = &T{"I'm a T."}
    u.setValue("Purple")
    u.speak()

    fmt.Println("Making copy of a as u, colors and types should match")
    u = a.clone()
    u.speak()
    a.speak()
    fmt.Println("Assigning new color to u, A's color should be unchanged.")
    u.setValue("Orange")
    u.speak()
    a.speak()

    fmt.Println("Assigning u to reference same object as b, colors and types should match")
    u = b
    u.speak()
    b.speak()
    fmt.Println("Assigning new color to u. Since u,b references same object b's color changes as well")
    u.setValue("Yellow")
    u.speak()
    b.speak()
}
