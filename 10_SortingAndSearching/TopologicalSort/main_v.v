// Rosetta Code: Topological sort - https://rosettacode.org/wiki/Topological_sort
// Transliterated from main_c.c (Rosetta Code has no V solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
fn data(dw01_extra string) []string {
	return [
		'des_system_lib std synopsys std_cell_lib des_system_lib dw02 dw01 ramlib ieee',
		'dw01 ieee dw01 dware gtech ' + dw01_extra,
		'dw02 ieee dw02 dware',
		'dw03 std synopsys dware dw03 dw02 dw01 ieee gtech',
		'dw04 dw04 ieee dw01 dware gtech',
		'dw05 dw05 ieee dware',
		'dw06 dw06 ieee dware',
		'dw07 ieee dware',
		'dware ieee dware',
		'gtech ieee gtech',
		'ramlib std ieee',
		'std_cell_lib ieee std_cell_lib',
		'synopsys',
	]
}

// Kahn's algorithm, one dependency level at a time (each level sorted alphabetically).
// Returns none when the dependencies cannot be ordered.
fn levels(lines []string) ?[][]string {
	mut deps := map[string][]string{}
	for line in lines {
		parts := line.fields()
		lib := parts[0]
		if lib !in deps {
			deps[lib] = []string{}
		}
		for d in parts[1..] {
			if d == lib {
				continue // ignore self dependencies
			}
			if d !in deps[lib] {
				deps[lib] << d
			}
			if d !in deps {
				deps[d] = []string{}
			}
		}
	}
	mut done := map[string]bool{}
	mut result := [][]string{}
	for done.len < deps.len {
		mut ready := []string{}
		for k, s in deps {
			if done[k] {
				continue
			}
			mut all := true
			for d in s {
				if !done[d] {
					all = false
				}
			}
			if all {
				ready << k
			}
		}
		if ready.len == 0 {
			return none
		}
		ready.sort()
		for r in ready {
			done[r] = true
		}
		result << ready
	}
	return result
}

fn main() {
	println('Compile order, one dependency level per line:')
	lv := levels(data('')) or { return }
	for i, level in lv {
		println('${i + 1}: ${level.join(' ')}')
	}
	println('\nWith dw04 added to the dependencies of dw01:')
	if _ := levels(data('dw04')) {
		println('orderable')
	} else {
		println('unorderable: dependency cycle detected')
	}
}
