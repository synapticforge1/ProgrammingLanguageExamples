package main

import (
	"fmt"
	"reflect"
	"sort"
)

func noArgs() {}

func fixedArgs(x int, y int) {
	fmt.Printf("x=%v, y=%v\n", x, y)
}

func optArgs(x ...int) {
	if len(x) == 0 {
		fmt.Println(1)
	} else {
		fmt.Println(x[0])
	}
}

func varArgs(v ...interface{}) {
	fmt.Println(v)
}

func returnSomething() int {
	return 1
}

func isBuiltin(x interface{}) {
	name := reflect.ValueOf(x).String()
	_, found := reflect.TypeOf(x).MethodByName(name)
	fmt.Println(found)
}

func takesAnything(args []interface{}, kwargs map[string]interface{}) {
	for _, each := range args {
		fmt.Println(each)
	}
	var keys []string
	for k := range kwargs {
		keys = append(keys, k)
	}
	sort.Strings(keys)
	for _, k := range keys {
		fmt.Printf("%s:%v\n", k, kwargs[k])
	}

	// wrapped_fn is not defined in the original Python code, so it's not clear what it should do.
	// Therefore, it's commented out here.
	// wrapped_fn(args, kwargs)
}

func main() {
	noArgs()

	fixedArgs(1, 2)
	fixedArgs(2, 1)

	myargs := []int{1, 2}
	fixedArgs(myargs[0], myargs[1])

	optArgs()
	optArgs(3.141)

	varArgs(1, 2, 3)
	varArgs(1, []interface{}{2, 3})
	varArgs()

	fixedArgs(1, 2)

	if true {
		noArgs()
	}

	_ = noArgs() == nil
	x := returnSomething()

	isBuiltin(pow)
	isBuiltin(isBuiltin)

	takesAnything([]interface{}{1, "two", 3.14}, map[string]interface{}{"arg1": "value1", "arg2": 42})
}
