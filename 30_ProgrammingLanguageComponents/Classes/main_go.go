// Rosetta Code: Classes - https://rosettacode.org/wiki/Classes
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
package main

import "fmt"

// a basic "class."
// In quotes because Go does not use that term or have that exact concept.
// Go simply has types that can have methods.
type picnicBasket struct {
	nServings int // "instance variables"
	corkscrew bool
}

// a method (yes, Go uses the word method!)
func (b *picnicBasket) happy() bool {
	return b.nServings > 1 && b.corkscrew
}

// a "constructor." Go idiom: a function newType that returns a new object.
func newPicnicBasket(nPeople int) *picnicBasket {
	return &picnicBasket{nPeople, nPeople > 0}
}

// The shared second class: a population counter, a name, a gender and an age.
type myOtherClass struct {
	name, gender, age string
}

var count int // Population of myOtherClass objects

func newMyOtherClass(name, gender, age string) *myOtherClass {
	count++
	return &myOtherClass{name, gender, age}
}

// how to instantiate it.
func main() {
	var pb picnicBasket          // create on stack (probably)
	pbp := &picnicBasket{}       // create on heap.  pbp is pointer to object.
	forTwo := newPicnicBasket(2) // using constructor
	_ = pb.happy() || pbp.happy() || forTwo.happy()

	person1 := newMyOtherClass("John", "Male", "-")
	fmt.Printf("Name: %s\tGender: %s\tAge: %s\n", person1.name, person1.gender, person1.age)
	fmt.Println()

	person2 := newMyOtherClass("Jane", "Female", "23")
	fmt.Printf("Name: %s\tGender: %s\tAge: %s\n", person2.name, person2.gender, person2.age)
}
