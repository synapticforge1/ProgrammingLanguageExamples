package main

import "fmt"

type MyClass struct{}

func (mc *MyClass) instanceMethod(s string) {
	fmt.Println(s)
}

func staticMethod(s string) {
	fmt.Println(s)
}

func main() {
	mc := MyClass{}
	mc.instanceMethod("Hello instance world!")
	staticMethod("Hello static world!")
}
