// Rosetta Code: Menu - https://rosettacode.org/wiki/Menu
// Based on the Rosetta Code V solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Changed: the menu layout, the Exit item and the loop follow main_py.py (same output in every language).
import os

const list = ['fee fie', 'huff and puff', 'mirror mirror', 'tick tock', 'Exit']

fn main() {
	for {
		pick := menu(list)
		if pick == -1 || list[pick - 1] == 'Exit' {
			print('\nGoodbye!\n')
			break
		}
		print('\nYou chose : ${list[pick - 1]}\n')
	}
}

fn menu(list []string) int {
	mut index := -1
	if list.len == 0 {
		return -1
	}
	for index < 1 || index > list.len {
		print('\n   M E N U\n\n')
		for key, value in list {
			print('${key + 1}: ${value}\n')
		}
		print('\nEnter your choice 1 - ${list.len} : ')
		os.flush()
		line := os.get_raw_line()
		if line.len == 0 {
			return -1
		}
		index = line.trim_space().int()
	}
	return index
}
