// Rosetta Code: Synchronous concurrency - https://rosettacode.org/wiki/Synchronous_concurrency
// Transliterated from main_go.go (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"
import "core:os"
import "core:strings"
import "core:sync"
import "core:thread"

// One shared line slot, handed over under a mutex (the unbuffered channel of the Go version).
Shared :: struct {
	mu:          sync.Mutex,
	cv:          sync.Cond,
	line:        string,
	has_line:    bool,
	done:        bool,
	count_ready: bool,
	count:       int,
}

shared: Shared

// The printer thread prints every line from the reader and counts them.
printer :: proc(t: ^thread.Thread) {
	sync.mutex_lock(&shared.mu)
	for {
		for !shared.has_line && !shared.done {
			sync.cond_wait(&shared.cv, &shared.mu)
		}
		if !shared.has_line {
			break
		}
		fmt.println(shared.line)
		shared.count += 1
		shared.has_line = false
		sync.cond_broadcast(&shared.cv)
	}
	shared.count_ready = true // send the count back to the reader
	sync.cond_broadcast(&shared.cv)
	sync.mutex_unlock(&shared.mu)
}

main :: proc() {
	t := thread.create(printer)
	thread.start(t)

	// The reader (main thread) reads every line of the file and passes it on.
	data, err := os.read_entire_file_from_path("rsc/input.txt", context.allocator)
	if err != nil {
		fmt.eprintln("cannot read rsc/input.txt")
		os.exit(1)
	}
	text := string(data)
	for l in strings.split_lines_iterator(&text) {
		sync.mutex_lock(&shared.mu)
		for shared.has_line {
			sync.cond_wait(&shared.cv, &shared.mu)
		}
		shared.line = l
		shared.has_line = true
		sync.cond_broadcast(&shared.cv)
		sync.mutex_unlock(&shared.mu)
	}

	sync.mutex_lock(&shared.mu)
	for shared.has_line {
		sync.cond_wait(&shared.cv, &shared.mu)
	}
	shared.done = true
	sync.cond_broadcast(&shared.cv)
	for !shared.count_ready {
		sync.cond_wait(&shared.cv, &shared.mu)
	}
	n := shared.count
	sync.mutex_unlock(&shared.mu)

	thread.join(t)
	thread.destroy(t)
	fmt.printf("Printed %d lines.\n", n)
}
