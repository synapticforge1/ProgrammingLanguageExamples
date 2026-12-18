// Rosetta Code: Remove lines from a file - https://rosettacode.org/wiki/Remove_lines_from_a_file
// Transliterated from main_py.py (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Works in a fresh work_odin/ folder (D82): copies rsc/input_original.txt there, removes 3 lines from line 2, prints before and after, cleans up (os.remove_all fails on a non-empty folder with this nightly on Windows, so the file and the folder are removed one by one). Retries removal (Windows can briefly hold a deleted file).
package main

import "core:fmt"
import "core:os"
import "core:strings"
import "core:time"

// Windows can briefly hold a deleted file: retry the removal up to 50 times, 20 ms apart.
remove_work :: proc() {
	for _ in 0 ..< 50 {
		os.remove("work_odin/input.txt")
		os.remove("work_odin")
		if !os.exists("work_odin") do return
		time.sleep(20 * time.Millisecond)
	}
	fmt.println("cannot remove work_odin")
	os.exit(1)
}

remove_lines :: proc(name, file_name: string, start_line, num_lines: int) {
	assert(len(file_name) > 0 && start_line >= 1 && num_lines >= 1, "Invalid input parameters")
	data, err := os.read_entire_file_from_path(file_name, context.allocator)
	if err != nil {
		fmt.printfln("%s does not exist", name)
		return
	}
	defer delete(data)
	text := string(data)

	// a final newline leaves an empty last piece: it is not a line
	ends_with_newline := strings.has_suffix(text, "\n")
	lines := strings.split(text, "\n")
	defer delete(lines)
	size := len(lines)
	if ends_with_newline do size -= 1

	if start_line > size {
		fmt.println("The starting line is beyond the length of the file")
		return
	}
	n := num_lines
	if start_line + num_lines - 1 > size {
		fmt.println("Attempting to remove some lines which are beyond the end of the file")
		n = size - start_line + 1
	}

	kept: [dynamic]string
	defer delete(kept)
	for i in 0 ..< size {
		if i < start_line - 1 || i >= start_line - 1 + n {
			append(&kept, lines[i])
		}
	}
	joined := strings.join(kept[:], "\n")
	defer delete(joined)
	out := strings.concatenate({joined, "\n" if ends_with_newline else ""})
	defer delete(out)
	_ = os.write_entire_file_from_bytes(file_name, transmute([]u8)out)
}

print_file :: proc(name, file_name, message: string) {
	data, err := os.read_entire_file_from_path(file_name, context.allocator)
	if err != nil {
		fmt.printfln("%s does not exist", name)
		return
	}
	defer delete(data)
	fmt.printfln("\nContents of %s %s:", name, message)
	text := string(data)
	lines := strings.split(text, "\n")
	defer delete(lines)
	size := len(lines)
	if strings.has_suffix(text, "\n") do size -= 1
	for i in 0 ..< size {
		fmt.println(strings.trim_space(lines[i]))
	}
}

main :: proc() {
	remove_work()
	if err := os.make_directory_all("work_odin"); err != nil {
		fmt.println(err)
		return
	}
	data, _ := os.read_entire_file_from_path("rsc/input_original.txt", context.allocator)
	defer delete(data)
	_ = os.write_entire_file_from_bytes("work_odin/input.txt", data)

	print_file("input.txt", "work_odin/input.txt", "before removal")
	remove_lines("input.txt", "work_odin/input.txt", 2, 3)
	print_file("input.txt", "work_odin/input.txt", "after removal of 3 lines starting from the second")
	remove_work()
}
