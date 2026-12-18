// Rosetta Code: Simple database - https://rosettacode.org/wiki/Simple_database
// Transliterated from main_py.py (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Works on a copy of rsc/simdb.csv in work_odin/ (D82, removed at the end; removal retries because Windows can briefly hold a deleted file). -h help text and Python's repr quoting rules are not reproduced.
package main

import "core:fmt"
import "core:os"
import "core:strings"
import "core:time"

WORK :: "work_odin"
DB :: "work_odin/simdb.csv"

Row :: []string

Args :: struct {
	command:     string,
	desc, tag:   string,
	date:        string,
	fields:      [dynamic][2]string,
	interactive: bool,
}

// ---- CSV (quotes, doubled quotes, commas) ----
parse_csv :: proc(s: string) -> [dynamic]Row {
	rows: [dynamic]Row
	row: [dynamic]string
	f: strings.Builder
	inq, any := false, false
	i := 0
	for i < len(s) {
		c := s[i]
		if inq {
			if c == '"' {
				if i + 1 < len(s) && s[i + 1] == '"' {
					strings.write_byte(&f, '"')
					i += 1
				} else {
					inq = false
				}
			} else {
				strings.write_byte(&f, c)
			}
		} else if c == '"' {
			inq, any = true, true
		} else if c == ',' {
			append(&row, strings.clone(strings.to_string(f)))
			strings.builder_reset(&f)
			any = true
		} else if c == '\n' || c == '\r' {
			if c == '\r' && i + 1 < len(s) && s[i + 1] == '\n' {
				i += 1
			}
			if any || strings.builder_len(f) > 0 {
				append(&row, strings.clone(strings.to_string(f)))
				append(&rows, row[:])
			}
			row = nil
			strings.builder_reset(&f)
			any = false
		} else {
			strings.write_byte(&f, c)
			any = true
		}
		i += 1
	}
	if any || strings.builder_len(f) > 0 {
		append(&row, strings.clone(strings.to_string(f)))
		append(&rows, row[:])
	}
	return rows
}

csv_line :: proc(b: ^strings.Builder, row: Row) {
	for f, i in row {
		if i > 0 {
			strings.write_byte(b, ',')
		}
		if strings.contains_any(f, ",\"\r\n") {
			strings.write_byte(b, '"')
			for c in transmute([]u8)f {
				if c == '"' {
					strings.write_byte(b, '"')
				}
				strings.write_byte(b, c)
			}
			strings.write_byte(b, '"')
		} else {
			strings.write_string(b, f)
		}
	}
	strings.write_byte(b, '\n')
}

read_text :: proc() -> string {
	data, err := os.read_entire_file_from_path(DB, context.allocator)
	if err != nil {
		return ""
	}
	return string(data)
}

write_text :: proc(path: string, text: string) {
	err := os.write_entire_file_from_bytes(path, transmute([]u8)text)
	if err != nil {
		fmt.eprintln("cannot write", path)
	}
}

fld :: proc(r: Row, i: int) -> string {
	return r[i] if i < len(r) else ""
}

print_record :: proc(r: Row) {
	fmt.printf("\nDate: %s\nTag: %s\nDesc: %s\nFields: %s\n", fld(r, 3), fld(r, 1), fld(r, 0), fld(r, 2))
}

// ---- commands ----
do_add :: proc(a: ^Args) {
	// a Python dict: a repeated key keeps its first place and takes the last value
	keys, vals: [dynamic]string
	for kv in a.fields {
		found := false
		for k, j in keys {
			if k == kv[0] {
				vals[j] = kv[1]
				found = true
			}
		}
		if !found {
			append(&keys, kv[0])
			append(&vals, kv[1])
		}
	}
	fb: strings.Builder
	strings.write_byte(&fb, '{')
	for k, j in keys {
		if j > 0 {
			strings.write_string(&fb, ", ")
		}
		fmt.sbprintf(&fb, "'%s': '%s'", k, vals[j])
	}
	strings.write_byte(&fb, '}')
	b: strings.Builder
	strings.write_string(&b, read_text())
	csv_line(&b, Row{a.desc, a.tag, strings.to_string(fb), a.date})
	write_text(DB, strings.to_string(b))
	fmt.println("Added record to simdb.csv")
}

do_remove :: proc(a: ^Args) {
	if len(a.desc) == 0 {
		fmt.println("Error: -d (description) is required to identify the record to remove.")
		return
	}
	if !os.exists(DB) {
		fmt.println("Database not found.")
		return
	}
	b: strings.Builder
	for r in parse_csv(read_text()) {
		if r[0] != a.desc {
			csv_line(&b, r)
		}
	}
	write_text(DB, strings.to_string(b))
	fmt.printf("Removed records matching \"%s\"\n", a.desc)
}

do_pl :: proc() {
	if !os.exists(DB) {
		fmt.println("Database empty or not found.")
		return
	}
	rows := parse_csv(read_text())
	if len(rows) > 0 {
		print_record(rows[len(rows) - 1])
	} else {
		fmt.println("No records found.")
	}
}

do_pt :: proc(a: ^Args) {
	if len(a.tag) == 0 {
		fmt.println("Error: -t (tag) is required for this command.")
		return
	}
	if !os.exists(DB) {
		fmt.println("Database not found.")
		return
	}
	for r in parse_csv(read_text()) {
		if len(r) > 1 && r[1] == a.tag {
			print_record(r)
		}
	}
}

do_pa :: proc() {
	if !os.exists(DB) {
		fmt.println("Database not found.")
		return
	}
	recs: [dynamic]Row
	for r in parse_csv(read_text()) {
		if len(r) >= 4 {
			append(&recs, r)
		}
	}
	if len(recs) == 0 {
		fmt.println("No records to display.")
		return
	}
	// insertion sort: stable
	for i in 1 ..< len(recs) {
		key := recs[i]
		j := i - 1
		for j >= 0 && recs[j][3] > key[3] {
			recs[j + 1] = recs[j]
			j -= 1
		}
		recs[j + 1] = key
	}
	for r in recs {
		print_record(r)
	}
}

// returns false when the session should end
run_logic :: proc(a: ^Args) -> bool {
	switch a.command {
	case "exit":
		fmt.println("Exiting...")
		return false
	case "add":
		if len(a.date) == 0 {
			dt, _ := time.time_to_datetime(time.now())
			a.date = fmt.aprintf("%04d-%02d-%02dT%02d:%02d:%02d.000000+00:00", dt.year, dt.month, dt.day, dt.hour, dt.minute, dt.second)
		}
		do_add(a)
	case "remove":
		do_remove(a)
	case "pl":
		do_pl()
	case "pt":
		do_pt(a)
	case "pa":
		do_pa()
	}
	return true
}

parse_args :: proc(t: []string) -> (a: Args, ok: bool) {
	a.command = "pa"
	have := false
	i := 0
	for i < len(t) {
		s := t[i]
		switch s {
		case "-d", "--description":
			if i + 1 >= len(t) {return a, false}
			i += 1
			a.desc = t[i]
		case "-t", "--tag":
			if i + 1 >= len(t) {return a, false}
			i += 1
			a.tag = t[i]
		case "-D", "--date":
			if i + 1 >= len(t) {return a, false}
			i += 1
			a.date = t[i]
		case "-f", "--field":
			if i + 2 >= len(t) {return a, false}
			append(&a.fields, [2]string{t[i + 1], t[i + 2]})
			i += 2
		case "-i", "--interactive":
			a.interactive = true
		case "add", "remove", "pl", "pt", "pa", "exit":
			if have {return a, false}
			a.command = s
			have = true
		case:
			return a, false
		}
		i += 1
	}
	return a, true
}

// shlex.split: whitespace, 'single' and "double" quotes
shlex :: proc(s: string) -> []string {
	res: [dynamic]string
	cur: strings.Builder
	in_tok := false
	q: u8 = 0
	for c in transmute([]u8)s {
		if q != 0 {
			if c == q {
				q = 0
			} else {
				strings.write_byte(&cur, c)
			}
		} else if c == '\'' || c == '"' {
			q = c
			in_tok = true
		} else if c == ' ' || c == '\t' {
			if in_tok {
				append(&res, strings.clone(strings.to_string(cur)))
				strings.builder_reset(&cur)
				in_tok = false
			}
		} else {
			strings.write_byte(&cur, c)
			in_tok = true
		}
	}
	if in_tok {
		append(&res, strings.clone(strings.to_string(cur)))
	}
	return res[:]
}

start_interactive :: proc() {
	fmt.println("--- SimDB Interactive Mode (Type 'exit' to quit) ---")
	// all of stdin is read first, then taken one line per prompt
	all: [dynamic]u8
	buf: [4096]u8
	for {
		count, _ := os.read(os.stdin, buf[:])
		if count <= 0 {
			break
		}
		append(&all, ..buf[:count])
	}
	rest := string(all[:])
	for {
		fmt.print("\nsimdb> ")
		if len(rest) == 0 {
			break
		}
		l, _ := strings.split_lines_iterator(&rest)
		line := strings.trim_space(l)
		if len(line) == 0 {
			continue
		}
		a, ok := parse_args(shlex(line))
		if !ok {
			fmt.eprintln("simdb: invalid arguments")
			continue
		}
		if !run_logic(&a) {
			break
		}
	}
}

// Windows can briefly hold a deleted file, so removal retries.
remove_work :: proc() {
	for _ in 0 ..< 50 {
		os.remove(DB)
		os.remove(WORK)
		if !os.exists(WORK) {
			return
		}
		time.sleep(20 * time.Millisecond)
	}
	os.remove(DB)
	if err := os.remove(WORK); err != nil && os.exists(WORK) {
		fmt.eprintln("cannot remove", WORK)
		os.exit(1)
	}
}

main :: proc() {
	remove_work()
	os.make_directory_all(WORK)
	data, err := os.read_entire_file_from_path("rsc/simdb.csv", context.allocator)
	if err != nil {
		fmt.eprintln("missing rsc/simdb.csv")
		os.exit(1)
	}
	write_text(DB, string(data))
	a, ok := parse_args(os.args[1:])
	if ok {
		if a.interactive {
			start_interactive()
		} else {
			run_logic(&a)
		}
	}
	remove_work()
}
