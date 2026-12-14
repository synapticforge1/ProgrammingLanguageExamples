// Rosetta Code: Multi-dimensional array - https://rosettacode.org/wiki/Multi-dimensional_array
// Transliterated from main_py.py (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"

// A 2-D array kept in one flat array; fortran selects column-major (order='F') storage.
Matrix :: struct {
	data:    [4]int,
	rows:    int,
	cols:    int,
	fortran: bool,
}

get :: proc(m: Matrix, i, j: int) -> int {
	return m.data[j * m.rows + i] if m.fortran else m.data[i * m.cols + j]
}

print_vec :: proc(v: []int) {
	fmt.print("[")
	for x, k in v {
		if k > 0 {
			fmt.print(" ")
		}
		fmt.print(x)
	}
	fmt.print("]")
}

print_matrix :: proc(name: string, m: Matrix) {
	fmt.printfln("%s:", name)
	for i in 0 ..< m.rows {
		row: [2]int
		for j in 0 ..< m.cols {
			row[j] = get(m, i, j)
		}
		fmt.print("[" if i == 0 else " ")
		print_vec(row[:])
		fmt.println("]" if i == m.rows - 1 else "")
	}
	fmt.println()
}

// a.reshape(-1): row by row (C order)
reshape :: proc(m: Matrix, out: ^[4]int) {
	k := 0
	for i in 0 ..< m.rows {
		for j in 0 ..< m.cols {
			out[k] = get(m, i, j)
			k += 1
		}
	}
}

// a.reshape(-1, order='F'): column by column
reshape_order_f :: proc(m: Matrix, out: ^[4]int) {
	k := 0
	for j in 0 ..< m.cols {
		for i in 0 ..< m.rows {
			out[k] = get(m, i, j)
			k += 1
		}
	}
}

main :: proc() {
	a := Matrix{{1, 2, 3, 4}, 2, 2, false} // stored 1 2 3 4, row-major
	b := Matrix{{1, 3, 2, 4}, 2, 2, true}  // same values, stored column-major
	out: [4]int

	print_matrix("a", a)
	print_matrix("b", b)
	reshape(a, &out)
	fmt.println("reshaped a:")
	print_vec(out[:])
	fmt.println("\n")
	reshape(b, &out)
	fmt.println("reshaped b:")
	print_vec(out[:])
	fmt.println("\n")
	reshape_order_f(b, &out)
	fmt.println("reshaped b order a:")
	print_vec(out[:])
	fmt.println()
}
