// Rosetta Code: Topological sort - https://rosettacode.org/wiki/Topological_sort
// Transliterated from main_go.go (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"
import "core:slice"
import "core:strings"

DATA := [?]string{
	"des_system_lib std synopsys std_cell_lib des_system_lib dw02 dw01 ramlib ieee",
	"dw01 ieee dw01 dware gtech",
	"dw02 ieee dw02 dware",
	"dw03 std synopsys dware dw03 dw02 dw01 ieee gtech",
	"dw04 dw04 ieee dw01 dware gtech",
	"dw05 dw05 ieee dware",
	"dw06 dw06 ieee dware",
	"dw07 ieee dware",
	"dware ieee dware",
	"gtech ieee gtech",
	"ramlib std ieee",
	"std_cell_lib ieee std_cell_lib",
	"synopsys",
}

index_of :: proc(names: []string, name: string) -> int {
	for n, i in names {
		if n == name {
			return i
		}
	}
	return -1
}

// Kahn's algorithm, one dependency level at a time (each level sorted alphabetically).
// Returns the levels and false when the dependencies cannot be ordered.
levels :: proc(dw01_extra: string) -> ([dynamic][dynamic]string, bool) {
	n := len(DATA)
	names: [dynamic]string
	deps := make([][]string, n)
	for line, i in DATA {
		l := line
		if i == 1 {
			l = strings.concatenate({line, " ", dw01_extra})
		}
		words := strings.fields(l)
		append(&names, words[0])
		deps[i] = words[1:]
	}
	for ds in deps {
		for d in ds {
			if index_of(names[:], d) < 0 {
				append(&names, d)
			}
		}
	}
	n = len(names)
	finished := make([]bool, n)
	dep_of :: proc(deps: [][]string, i: int) -> []string {
		return deps[i] if i < len(deps) else nil
	}
	result: [dynamic][dynamic]string
	count := 0
	for count < n {
		ready: [dynamic]string
		for i in 0 ..< n {
			if finished[i] {
				continue
			}
			ok := true
			for d in dep_of(deps, i) {
				if d == names[i] {
					continue
				}
				k := index_of(names[:], d)
				if k < 0 || !finished[k] {
					ok = false
					break
				}
			}
			if ok {
				append(&ready, names[i])
			}
		}
		if len(ready) == 0 {
			return result, false
		}
		slice.sort(ready[:])
		for r in ready {
			finished[index_of(names[:], r)] = true
		}
		count += len(ready)
		append(&result, ready)
	}
	return result, true
}

main :: proc() {
	fmt.println("Compile order, one dependency level per line:")
	order, _ := levels("")
	for level, i in order {
		fmt.printf("%d: %s\n", i + 1, strings.join(level[:], " "))
	}
	fmt.println("\nWith dw04 added to the dependencies of dw01:")
	_, ok := levels("dw04")
	fmt.println("orderable" if ok else "unorderable: dependency cycle detected")
}
