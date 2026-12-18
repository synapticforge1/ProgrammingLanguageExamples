// Rosetta Code: Simple database - https://rosettacode.org/wiki/Simple_database
// Transliterated from main_py.py (Rosetta Code has no V solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Works on a copy of rsc/simdb.csv in work_v/ (D82, removed at the end; removal retries because Windows can briefly hold a deleted file). -h help text and Python's repr quoting rules are not reproduced.
import os
import time

const work = 'work_v'
const db = 'work_v/simdb.csv'

struct Args {
mut:
	command     string = 'pa'
	desc        string
	tag         string
	date        string
	fields      [][]string
	interactive bool
}

// ---- CSV (quotes, doubled quotes, commas) ----
fn parse_csv(s string) [][]string {
	mut rows := [][]string{}
	mut row := []string{}
	mut f := []u8{}
	mut inq := false
	mut any := false
	mut i := 0
	for i < s.len {
		c := s[i]
		if inq {
			if c == `"` {
				if i + 1 < s.len && s[i + 1] == `"` {
					f << `"`
					i++
				} else {
					inq = false
				}
			} else {
				f << c
			}
		} else if c == `"` {
			inq = true
			any = true
		} else if c == `,` {
			row << f.bytestr()
			f.clear()
			any = true
		} else if c == `\n` || c == `\r` {
			if c == `\r` && i + 1 < s.len && s[i + 1] == `\n` {
				i++
			}
			if any || f.len > 0 {
				row << f.bytestr()
				rows << row
			}
			row = []string{}
			f.clear()
			any = false
		} else {
			f << c
			any = true
		}
		i++
	}
	if any || f.len > 0 {
		row << f.bytestr()
		rows << row
	}
	return rows
}

fn csv_line(row []string) string {
	mut parts := []string{}
	for f in row {
		if f.contains(',') || f.contains('"') || f.contains('\r') || f.contains('\n') {
			parts << '"' + f.replace('"', '""') + '"'
		} else {
			parts << f
		}
	}
	return parts.join(',') + '\n'
}

fn read_rows() [][]string {
	return parse_csv(os.read_file(db) or { '' })
}

fn fld(r []string, i int) string {
	return if i < r.len { r[i] } else { '' }
}

fn print_record(r []string) {
	print('\nDate: ${fld(r, 3)}\nTag: ${fld(r, 1)}\nDesc: ${fld(r, 0)}\nFields: ${fld(r, 2)}\n')
}

// ---- commands ----
fn do_add(a Args) {
	// a Python dict: a repeated key keeps its first place and takes the last value
	mut keys := []string{}
	mut vals := []string{}
	for kv in a.fields {
		j := keys.index(kv[0])
		if j < 0 {
			keys << kv[0]
			vals << kv[1]
		} else {
			vals[j] = kv[1]
		}
	}
	mut parts := []string{}
	for i, k in keys {
		parts << "'${k}': '${vals[i]}'"
	}
	fields := '{' + parts.join(', ') + '}'
	mut fh := os.open_append(db) or { panic(err) }
	fh.write_string(csv_line([a.desc, a.tag, fields, a.date])) or { panic(err) }
	fh.close()
	print('Added record to simdb.csv\n')
}

fn do_remove(a Args) {
	if a.desc == '' {
		print('Error: -d (description) is required to identify the record to remove.\n')
		return
	}
	if !os.exists(db) {
		print('Database not found.\n')
		return
	}
	mut out := ''
	for r in read_rows() {
		if r[0] != a.desc {
			out += csv_line(r)
		}
	}
	os.write_file(db, out) or { panic(err) }
	print('Removed records matching "${a.desc}"\n')
}

fn do_pl() {
	if !os.exists(db) {
		print('Database empty or not found.\n')
		return
	}
	rows := read_rows()
	if rows.len > 0 {
		print_record(rows[rows.len - 1])
	} else {
		print('No records found.\n')
	}
}

fn do_pt(a Args) {
	if a.tag == '' {
		print('Error: -t (tag) is required for this command.\n')
		return
	}
	if !os.exists(db) {
		print('Database not found.\n')
		return
	}
	for r in read_rows() {
		if r.len > 1 && r[1] == a.tag {
			print_record(r)
		}
	}
}

fn do_pa() {
	if !os.exists(db) {
		print('Database not found.\n')
		return
	}
	mut recs := [][]string{}
	for r in read_rows() {
		if r.len >= 4 {
			recs << r
		}
	}
	if recs.len == 0 {
		print('No records to display.\n')
		return
	}
	// insertion sort: stable
	for i in 1 .. recs.len {
		key := recs[i]
		mut j := i - 1
		for j >= 0 && recs[j][3] > key[3] {
			recs[j + 1] = recs[j]
			j--
		}
		recs[j + 1] = key
	}
	for r in recs {
		print_record(r)
	}
}

fn pad(n int, w int) string {
	s := n.str()
	return '0'.repeat(if w > s.len { w - s.len } else { 0 }) + s
}

// returns false when the session should end
fn run_logic(mut a Args) bool {
	match a.command {
		'exit' {
			print('Exiting...\n')
			return false
		}
		'add' {
			if a.date == '' {
				t := time.utc()
				a.date = '${pad(t.year, 4)}-${pad(t.month, 2)}-${pad(t.day, 2)}T${pad(t.hour, 2)}:${pad(t.minute, 2)}:${pad(t.second, 2)}.${pad(t.nanosecond / 1000, 6)}+00:00'
			}
			do_add(a)
		}
		'remove' {
			do_remove(a)
		}
		'pl' {
			do_pl()
		}
		'pt' {
			do_pt(a)
		}
		'pa' {
			do_pa()
		}
		else {}
	}
	return true
}

fn parse_args(t []string) ?Args {
	mut a := Args{}
	mut have := false
	mut i := 0
	for i < t.len {
		s := t[i]
		match s {
			'-d', '--description' {
				if i + 1 >= t.len {
					return none
				}
				i++
				a.desc = t[i]
			}
			'-t', '--tag' {
				if i + 1 >= t.len {
					return none
				}
				i++
				a.tag = t[i]
			}
			'-D', '--date' {
				if i + 1 >= t.len {
					return none
				}
				i++
				a.date = t[i]
			}
			'-f', '--field' {
				if i + 2 >= t.len {
					return none
				}
				a.fields << [t[i + 1], t[i + 2]]
				i += 2
			}
			'-i', '--interactive' {
				a.interactive = true
			}
			'add', 'remove', 'pl', 'pt', 'pa', 'exit' {
				if have {
					return none
				}
				a.command = s
				have = true
			}
			else {
				return none
			}
		}
		i++
	}
	return a
}

// shlex.split: whitespace, 'single' and "double" quotes
fn shlex(s string) []string {
	mut res := []string{}
	mut cur := []u8{}
	mut in_tok := false
	mut q := u8(0)
	for c in s.bytes() {
		if q != 0 {
			if c == q {
				q = 0
			} else {
				cur << c
			}
		} else if c == `'` || c == `"` {
			q = c
			in_tok = true
		} else if c == ` ` || c == `\t` {
			if in_tok {
				res << cur.bytestr()
				cur.clear()
				in_tok = false
			}
		} else {
			cur << c
			in_tok = true
		}
	}
	if in_tok {
		res << cur.bytestr()
	}
	return res
}

fn start_interactive() {
	print("--- SimDB Interactive Mode (Type 'exit' to quit) ---\n")
	for {
		print('\nsimdb> ')
		flush_stdout()
		raw := os.get_raw_line()
		if raw == '' {
			break
		}
		line := raw.trim_space()
		if line == '' {
			continue
		}
		mut a := parse_args(shlex(line)) or {
			eprintln('simdb: invalid arguments')
			continue
		}
		if !run_logic(mut a) {
			break
		}
	}
}

fn remove_work() {
	for _ in 0 .. 50 {
		os.rmdir_all(work) or {}
		if !os.exists(work) {
			return
		}
		time.sleep(20 * time.millisecond)
	}
	os.rmdir_all(work) or { panic('cannot remove ' + work) }
}

fn main() {
	remove_work()
	os.mkdir_all(work) or { panic(err) }
	os.cp('rsc/simdb.csv', db) or { panic(err) }
	if mut a := parse_args(os.args[1..]) {
		if a.interactive {
			start_interactive()
		} else {
			run_logic(mut a)
		}
	}
	remove_work()
}
