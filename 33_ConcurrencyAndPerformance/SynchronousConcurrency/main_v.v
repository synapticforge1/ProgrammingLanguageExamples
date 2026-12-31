// Rosetta Code: Synchronous concurrency - https://rosettacode.org/wiki/Synchronous_concurrency
// Written for this collection from the task description (Rosetta Code has no V solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import os

// The printer thread prints each line it receives; when the lines channel
// is closed it sends back the number of lines printed.
fn printer(lines chan string, count chan int) {
	mut c := 0
	for {
		l := <-lines or { break }
		println(l)
		c++
	}
	count <- c
}

fn main() {
	lines := chan string{}
	count := chan int{}
	t := spawn printer(lines, count)

	for l in os.read_lines('rsc/input.txt') or { panic(err) } {
		lines <- l
	}
	lines.close()
	n := <-count
	t.wait()
	println('Printed ${n} lines.')
}
