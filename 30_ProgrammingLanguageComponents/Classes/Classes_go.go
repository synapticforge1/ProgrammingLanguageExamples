package main

import "fmt"

type MyClass struct {
	name1 int
}

var name2 int = 2

func (mc *MyClass) someMethod() {
	mc.name1 = 1
	name2 = 3
}

type MyOtherClass struct {
	name   string
	gender string
	age    interface{}
}

var count int = 0

func NewMyOtherClass(name string, gender string, age interface{}) *MyOtherClass {
	count++
	if age == nil {
		age = "-"
	}
	return &MyOtherClass{name: name, gender: gender, age: age}
}

func (moc *MyOtherClass) Destroy() {
	count--
}

func main() {
	myclass := MyClass{}
	myclass.someMethod()

	person1 := NewMyOtherClass("John", "Male", nil)
	fmt.Printf("Name: %s\tGender: %s\tAge: %v\n", person1.name, person1.gender, person1.age)
	fmt.Println()

	person2 := NewMyOtherClass("Jane", "Female", 23)
	fmt.Printf("Name: %s\tGender: %s\tAge: %v\n", person2.name, person2.gender, person2.age)
}
