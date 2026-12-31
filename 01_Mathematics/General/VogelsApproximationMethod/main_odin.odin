// Rosetta Code: Vogel's approximation method - https://rosettacode.org/wiki/Vogel's_approximation_method
// Transliterated from main_go.go (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"

N_ROWS :: 4
N_COLS :: 5

supply := [N_ROWS]int{50, 60, 50, 50}
demand := [N_COLS]int{30, 20, 70, 30, 60}

costs := [N_ROWS][N_COLS]int{
	{16, 16, 13, 22, 17},
	{14, 14, 13, 19, 15},
	{19, 19, 20, 23, 50},
	{50, 12, 50, 15, 11},
}

row_done: [N_ROWS]bool
col_done: [N_COLS]bool
results: [N_ROWS][N_COLS]int

MAX_INT32 :: 2147483647

// penalty, lowest cost and position of the lowest cost for row or column j
diff :: proc(j, l: int, is_row: bool) -> [3]int {
	min1 := MAX_INT32
	min2 := min1
	min_p := -1
	for i in 0 ..< l {
		done := col_done[i] if is_row else row_done[i]
		if done {
			continue
		}
		c := costs[j][i] if is_row else costs[i][j]
		if c < min1 {
			min2, min1, min_p = min1, c, i
		} else if c < min2 {
			min2 = c
		}
	}
	return {min2 - min1, min1, min_p}
}

max_penalty :: proc(len1, len2: int, is_row: bool) -> [4]int {
	md := -MAX_INT32 - 1
	pc, pm, mc := -1, -1, -1
	for i in 0 ..< len1 {
		done := row_done[i] if is_row else col_done[i]
		if done {
			continue
		}
		res := diff(i, len2, is_row)
		if res[0] > md {
			md = res[0] // max diff
			pm = i      // pos of max diff
			mc = res[1] // min cost
			pc = res[2] // pos of min cost
		}
	}
	if is_row {
		return {pm, pc, mc, md}
	}
	return {pc, pm, mc, md}
}

next_cell :: proc() -> [4]int {
	res1 := max_penalty(N_ROWS, N_COLS, true)
	res2 := max_penalty(N_COLS, N_ROWS, false)
	if res1[3] == res2[3] {
		if res1[2] < res2[2] {
			return res1
		}
		return res2
	}
	if res1[3] > res2[3] {
		return res2
	}
	return res1
}

main :: proc() {
	supply_left := 0
	for s in supply {
		supply_left += s
	}
	total_cost := 0
	for supply_left > 0 {
		cell := next_cell()
		r, c := cell[0], cell[1]
		q := min(demand[c], supply[r])
		demand[c] -= q
		if demand[c] == 0 {
			col_done[c] = true
		}
		supply[r] -= q
		if supply[r] == 0 {
			row_done[r] = true
		}
		results[r][c] = q
		supply_left -= q
		total_cost += q * costs[r][c]
	}

	fmt.println("    A   B   C   D   E")
	for i in 0 ..< N_ROWS {
		fmt.printf("%c", 'W' + rune(i))
		for item in results[i] {
			fmt.printf("  %2d", item)
		}
		fmt.println()
	}
	fmt.println()
	fmt.printf("Total Cost = %d\n", total_cost)
}
