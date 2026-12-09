// Rosetta Code: Sorting algorithms/Sleep sort - https://rosettacode.org/wiki/Sorting_algorithms/Sleep_sort
// Adapted from the Rosetta Code V (Vlang) solution (GFDL 1.3), updated for current V (spawn replaces go) and the shared test data. See ATTRIBUTION.md.
import time
import sync

fn main() {
	mut wg := sync.new_waitgroup()
	test_arr := [3, 1, 4, 1, 5, 9, 2, 6]
	println(test_arr.map(it.str()).join(' '))
	wg.add(test_arr.len)
	for i, value in test_arr {
		spawn sort(i, value, mut wg)
	}
	wg.wait()
	println('')
}

fn sort(id int, value int, mut wg sync.WaitGroup) {
	time.sleep(value * 50 * time.millisecond) // can change duration to second or others
	print('${value} ')
	wg.done()
}
