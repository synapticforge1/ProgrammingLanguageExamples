// Rosetta Code: Update a configuration file - https://rosettacode.org/wiki/Update_a_configuration_file
// Transliterated from main_py.py (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Works in a fresh work_odin/ folder (D82): copies rsc/config.txt there, updates that file in place, prints it back and removes work_odin/ (retries removal: Windows can briefly hold a deleted file).
// The option regex is matched by hand.
package main

import "core:fmt"
import "core:os"
import "core:strings"
import "core:time"

Entry :: struct {
	text:      string, // the line, or the option name
	value:     string,
	has_value: bool,
	is_option: bool,
	disabled:  bool,
}

contents: [dynamic]Entry

is_space :: proc(c: u8) -> bool {
	return c == ' ' || (c >= 9 && c <= 13)
}

is_word :: proc(c: u8) -> bool {
	return (c >= '0' && c <= '9') || (c >= 'A' && c <= 'Z') || (c >= 'a' && c <= 'z') || c == '_'
}

// the Python regex ^\s*(;*)\s*(\w+)(?:\s+(.+?))?\s*$
match_option :: proc(s: string) -> (disabled: bool, name: string, value: string, has_value: bool, ok: bool) {
	n := len(s)
	i := 0
	for i < n && is_space(s[i]) do i += 1
	j := i
	for j < n && s[j] == ';' do j += 1
	disabled = j > i
	i = j
	for i < n && is_space(s[i]) do i += 1
	k := i
	for k < n && is_word(s[k]) do k += 1
	if k == i do return
	name = s[i:k]
	if k == n {
		ok = true
		return
	}
	if !is_space(s[k]) do return
	m := k
	for m < n && is_space(s[m]) do m += 1
	e := n
	for e > m && is_space(s[e - 1]) do e -= 1
	ok = true
	if m == e do return
	value = s[m:e]
	has_value = true
	return
}

find_option :: proc(name: string) -> int {
	for e, i in contents {
		if e.is_option && e.text == name do return i
	}
	return -1
}

set_option :: proc(name: string, value: string, has_value: bool, disabled: bool) {
	upper := strings.to_upper(name)
	if i := find_option(upper); i >= 0 {
		contents[i].value = value
		contents[i].has_value = has_value
		contents[i].disabled = disabled
	} else {
		append(&contents, Entry{upper, value, has_value, true, disabled})
	}
}

parse_line :: proc(line: string) {
	a := 0
	b := len(line)
	for a < b && is_space(line[a]) do a += 1
	for b > a && is_space(line[b - 1]) do b -= 1
	// keep printable ASCII (and white space) only, like Python's string.printable
	clean: [dynamic]u8
	for c in transmute([]u8)line[a:b] {
		if (c >= 32 && c < 127) || (c >= 9 && c <= 13) do append(&clean, c)
	}
	s := string(clean[:])
	if disabled, name, value, has_value, ok := match_option(s); ok {
		upper := strings.to_upper(name)
		if find_option(upper) < 0 do set_option(upper, strings.clone(value), has_value, disabled)
	} else if len(s) == 0 || s[0] != ';' {
		e := len(line)
		for e > 0 && is_space(line[e - 1]) do e -= 1
		append(&contents, Entry{text = line[:e]})
	}
}

// Remove the work folder, retrying (Windows can briefly hold a deleted file).
remove_work :: proc() {
	for _ in 0 ..< 50 {
		os.remove("work_odin/config.txt")
		os.remove("work_odin")
		if !os.exists("work_odin") {
			return
		}
		time.sleep(20 * time.Millisecond)
	}
	os.remove("work_odin/config.txt")
	if os.remove("work_odin") != nil && os.exists("work_odin") {
		fmt.println("cannot remove work_odin")
		os.exit(1)
	}
}

main :: proc() {
	remove_work()
	if err := os.make_directory_all("work_odin"); err != nil {
		fmt.println(err)
		os.exit(1)
	}
	source, serr := os.read_entire_file_from_path("rsc/config.txt", context.allocator)
	if serr != nil {
		fmt.println("cannot read rsc/config.txt")
		os.exit(1)
	}
	if err := os.write_entire_file_from_bytes("work_odin/config.txt", source); err != nil {
		fmt.println("cannot write work_odin/config.txt")
		os.exit(1)
	}
	data, err := os.read_entire_file_from_path("work_odin/config.txt", context.allocator)
	if err != nil {
		fmt.println("cannot read work_odin/config.txt")
		os.exit(1)
	}
	lines := strings.split(string(data), "\n")
	if len(lines) > 0 && len(lines[len(lines) - 1]) == 0 do lines = lines[:len(lines) - 1]
	for line in lines do parse_line(line)
	set_option("needspeeling", "", false, true)
	set_option("seedsremoved", "", false, false)
	set_option("numberofbananas", "1024", true, false)
	set_option("numberofstrawberries", "62000", true, false)
	out: strings.Builder
	for e in contents {
		if e.is_option {
			if e.disabled do strings.write_string(&out, "; ")
			strings.write_string(&out, e.text)
			if e.has_value {
				strings.write_string(&out, " ")
				strings.write_string(&out, e.value)
			}
		} else {
			strings.write_string(&out, e.text)
		}
		strings.write_string(&out, "\n")
	}
	if err := os.write_entire_file_from_bytes("work_odin/config.txt", transmute([]u8)strings.to_string(out)); err != nil {
		fmt.println("cannot write work_odin/config.txt")
		os.exit(1)
	}
	back, _ := os.read_entire_file_from_path("work_odin/config.txt", context.allocator)
	fmt.print(string(back))
	remove_work()
}
