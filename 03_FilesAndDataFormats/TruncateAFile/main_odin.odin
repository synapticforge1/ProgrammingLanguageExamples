// Rosetta Code: Truncate a file - https://rosettacode.org/wiki/Truncate_a_file
// Transliterated from main_go.go (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// os.remove_all leaves a non-empty folder behind here (Windows, Odin nightly 2026-12), so the work files are removed one by one.
package main

import "core:fmt"
import "core:os"
import "core:time"

truncate_file :: proc(name: string, new_size: i64) {
	if !os.is_file(name) {
		fmt.println("File not found")
		return
	}
	f, err := os.open(name, {.Write})
	if err != nil {
		fmt.println(err)
		return
	}
	defer os.close(f)
	size, _ := os.file_size(f)
	if new_size >= size {
		fmt.println("Requested file size isn't less than existing size")
		return
	}
	if err := os.truncate(f, new_size); err != nil {
		fmt.println(err)
		return
	}
	fmt.printfln("Truncated test.txt to %d bytes", new_size)
}

size_of_file :: proc(name: string) -> i64 {
	f, _ := os.open(name)
	defer os.close(f)
	n, _ := os.file_size(f)
	return n
}

// remove_work retries removal (Windows can briefly hold a deleted file).
remove_work :: proc() {
	for _ in 0 ..< 50 {
		os.remove("work_odin/test.txt")
		os.remove("work_odin")
		if !os.exists("work_odin") {
			return
		}
		time.sleep(20 * time.Millisecond)
	}
	fmt.eprintln("cannot remove work_odin")
	os.exit(1)
}

main :: proc() {
	remove_work()
	if err := os.make_directory_all("work_odin"); err != nil {
		fmt.println(err)
		return
	}
	path := "work_odin/test.txt"
	if err := os.copy_file(path, "rsc/test.txt"); err != nil {
		fmt.println(err)
		return
	}
	fmt.printfln("before: test.txt has %d bytes", size_of_file(path))
	truncate_file(path, 10)
	data, _ := os.read_entire_file_from_path(path, context.allocator)
	fmt.printfln("after: test.txt has %d bytes: %s", size_of_file(path), string(data))
	truncate_file(path, 10)
	truncate_file("work_odin/missing.txt", 5)
	remove_work()
}
