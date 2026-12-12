// Rosetta Code: Dinesman's multiple-dwelling problem - https://rosettacode.org/wiki/Dinesman's_multiple-dwelling_problem
// Transliterated from main_c.c (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"

N_FLOORS :: 5
TOP :: N_FLOORS - 1
BAKER :: 0
COOPER :: 1
FLETCHER :: 2
MILLER :: 3
SMITH :: 4

names := [N_FLOORS]string{"Baker", "Cooper", "Fletcher", "Miller", "Smith"}
solution: [N_FLOORS]int
occupied: [N_FLOORS]bool

iabs :: proc(x: int) -> int {
	return -x if x < 0 else x
}

check :: proc(s: [N_FLOORS]int) -> bool {
	if s[BAKER] == TOP {return false}
	if s[COOPER] == 0 {return false}
	if s[FLETCHER] == 0 || s[FLETCHER] == TOP {return false}
	if s[MILLER] <= s[COOPER] {return false}
	if iabs(s[SMITH] - s[FLETCHER]) == 1 {return false}
	if iabs(s[COOPER] - s[FLETCHER]) == 1 {return false}
	return true
}

solve :: proc(person: int) -> bool {
	if person == N_FLOORS {
		if !check(solution) {return false}
		for i in 0 ..< N_FLOORS {
			fmt.printfln("%s %d", names[i], solution[i] + 1)
		}
		return true
	}
	for i in 0 ..< N_FLOORS {
		if occupied[i] {continue}
		solution[person] = i
		occupied[i] = true
		if solve(person + 1) {return true}
		occupied[i] = false
	}
	return false
}

main :: proc() {
	if !solve(0) {fmt.println("Nobody lives anywhere")}
}
