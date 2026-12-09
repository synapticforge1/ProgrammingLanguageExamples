// Rosetta Code: Parallel calculations - https://rosettacode.org/wiki/Parallel_calculations
// Written for this collection from the task description (Rosetta Code has no V solution; the Python version's algorithm, one spawned thread per number). Task text: GFDL 1.3. See ATTRIBUTION.md.
import math

const numbers = [u64(112272537195293), 112582718962171, 112272537095293, 115280098190773,
	115797840077099, 1099726829285419]

fn lowest_factor(n u64, start u64) u64 {
	if n % 2 == 0 {
		return 2
	}
	search_max := u64(math.sqrt(f64(n))) + 1
	mut i := start
	for i < search_max {
		if n % i == 0 {
			return i
		}
		i += 2
	}
	return n
}

fn main() {
	mut threads := []thread u64{}
	for n in numbers {
		threads << spawn lowest_factor(n, 3)
	}
	// wait() returns the results in spawn order, never in completion order
	lowest := threads.wait()

	println('For these numbers:')
	for n in numbers {
		println(n)
	}

	mut best := 0
	for i in 1 .. numbers.len {
		if lowest[i] > lowest[best] || (lowest[i] == lowest[best] && numbers[i] > numbers[best]) {
			best = i
		}
	}

	mut n := numbers[best]
	mut low := lowest[best]
	mut factors := []string{}
	for n > 1 {
		factors << low.str()
		n /= low
		low = lowest_factor(n, if low > 3 { low } else { 3 })
	}
	println('The one with the largest minimum prime factor is ${numbers[best]}:')
	println('All its prime factors in order are: [${factors.join(', ')}]')
}
