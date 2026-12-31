// Rosetta Code: Vogel's approximation method - https://rosettacode.org/wiki/Vogel's_approximation_method
// Based on the Rosetta Code V (Vlang) solution (GFDL 1.3), adapted to the shared test data and output format. See ATTRIBUTION.md.
// Vogel's approximation method (VAM), in V.
// Transportation problem from the task: contractors W X Y Z with
// supplies 50 60 50 50; tasks A B C D E with demands 30 20 70 30
// 60. Each iteration computes, for every active row and column,
// the penalty (difference between the two smallest active cell
// costs; for a line with a single active cell the penalty is that
// cell's cost, matching the worked trace on the task page). The
// line with the highest penalty wins, ties broken by the line's
// lowest cell cost and then by line order (columns A-E, then rows
// W-Z); as much as possible is allocated to the cheapest cell of
// the winning line. Prints the final plan (a grid, as the other languages do) with
// its total cost (3100 for this instance).

fn main() {
	firms := ['W', 'X', 'Y', 'Z']
	cost := [
		[16, 16, 13, 22, 17],
		[14, 14, 13, 19, 15],
		[19, 19, 20, 23, 50],
		[50, 12, 50, 15, 11],
	]
	mut supply := [50, 60, 50, 50]
	mut demand := [30, 20, 70, 30, 60]
	mut alloc := [][]int{len: 4, init: []int{len: 5}}
	for {
		mut remaining := 0
		for d in demand {
			remaining += d
		}
		if remaining == 0 {
			break
		}
		// penalties: lines 0..4 are columns A..E, 5..8 rows W..Z
		mut best_line := -1
		mut best_penalty := -1
		mut best_low := 1 << 30
		for line in 0 .. 9 {
			mut cells := []int{}
			if line < 5 {
				for r in 0 .. 4 {
					if supply[r] > 0 && demand[line] > 0 {
						cells << cost[r][line]
					}
				}
			} else {
				r := line - 5
				for c in 0 .. 5 {
					if supply[r] > 0 && demand[c] > 0 {
						cells << cost[r][c]
					}
				}
			}
			if cells.len == 0 {
				continue
			}
			cells.sort()
			penalty := if cells.len == 1 { cells[0] } else { cells[1] - cells[0] }
			if penalty > best_penalty || (penalty == best_penalty && cells[0] < best_low) {
				best_line = line
				best_penalty = penalty
				best_low = cells[0]
			}
		}
		// allocate to the cheapest cell of the winning line
		mut br := -1
		mut bc := -1
		mut bcost := 1 << 30
		if best_line < 5 {
			bc = best_line
			for r in 0 .. 4 {
				if supply[r] > 0 && demand[bc] > 0 && cost[r][bc] < bcost {
					bcost = cost[r][bc]
					br = r
				}
			}
		} else {
			br = best_line - 5
			for c in 0 .. 5 {
				if supply[br] > 0 && demand[c] > 0 && cost[br][c] < bcost {
					bcost = cost[br][c]
					bc = c
				}
			}
		}
		amount := if supply[br] < demand[bc] { supply[br] } else { demand[bc] }
		alloc[br][bc] += amount
		supply[br] -= amount
		demand[bc] -= amount
	}
	mut total := 0
	println('    A   B   C   D   E')
	for r in 0 .. 4 {
		mut line := firms[r]
		for c in 0 .. 5 {
			total += alloc[r][c] * cost[r][c]
			line += '  ' + (if alloc[r][c] < 10 { ' ' } else { '' }) + alloc[r][c].str()
		}
		println(line)
	}
	println('\nTotal Cost = ${total}')
}
