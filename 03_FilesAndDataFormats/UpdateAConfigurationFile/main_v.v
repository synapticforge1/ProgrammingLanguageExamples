// Rosetta Code: Update a configuration file - https://rosettacode.org/wiki/Update_a_configuration_file
// Based on the Rosetta Code V solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Changed from the RC code: it reads the task's rsc/config.txt instead of a sample, "; NEEDSPEELING" has a space after the semicolon, and the file is work_v/config.txt; main copies rsc/config.txt into a fresh work_v/ folder and prints the updated file back from there, then removes work_v/ (D82; retries removal: Windows can briefly hold a deleted file).
// Update a configuration file: apply option edits (disable with a
// leading ';', enable, set a value, add-if-missing, drop duplicates)
// while preserving comments, parameter case and text layout rules
// from the task. Option names are rewritten in capitals; lines holding
// only semicolons are removed; whitespace is normalized.
import os
import time

// Remove the work folder, retrying (Windows can briefly hold a deleted file).
fn remove_work() {
	for _ in 0 .. 50 {
		os.rmdir_all('work_v') or {}
		if !os.exists('work_v') {
			return
		}
		time.sleep(20 * time.millisecond)
	}
	os.rmdir_all('work_v') or { panic('cannot remove work_v') }
}

fn clean_line(raw string) string {
	mut out := []u8{}
	for c in raw.bytes() {
		if c >= 32 && c < 127 {
			out << c
		} else if c == 9 {
			out << ` `
		}
	}
	return out.bytestr().trim_space()
}

fn update_config(text string) string {
	// desired end state
	wanted := {
		'NEEDSPEELING':       '; NEEDSPEELING'
		'SEEDSREMOVED':       'SEEDSREMOVED'
		'NUMBEROFBANANAS':    'NUMBEROFBANANAS 1024'
		'NUMBEROFSTRAWBERRIES': 'NUMBEROFSTRAWBERRIES 62000'
	}
	mut seen := map[string]bool{}
	mut out := []string{}
	for raw in text.trim_right('\n').split('\n') {
		line := clean_line(raw)
		if line == '' {
			out << ''
			continue
		}
		if line.starts_with('#') {
			out << line
			continue
		}
		// strip leading semicolons to find the option name
		mut rest := line
		for rest.starts_with(';') {
			rest = rest[1..].trim_space()
		}
		if rest == '' {
			continue // line of only semicolons
		}
		name := rest.split(' ')[0].to_upper()
		if name in wanted {
			if name in seen {
				continue // drop duplicate
			}
			seen[name] = true
			out << wanted[name]
		} else if line.starts_with(';') {
			// disabled unknown option: normalize to a single ';'
			out << ';' + rest
		} else {
			// enabled unknown option: capitalize name, keep data as-is
			parts := rest.split_nth(' ', 2)
			if parts.len == 2 {
				out << name + ' ' + parts[1]
			} else {
				out << name
			}
		}
	}
	for name, rendered in wanted {
		if name !in seen {
			out << rendered
		}
	}
	return out.join('\n')
}

fn main() {
	remove_work()
	os.mkdir_all('work_v') or { panic(err) }
	os.cp('rsc/config.txt', 'work_v/config.txt') or { panic(err) }
	updated := update_config(os.read_file('work_v/config.txt') or { panic(err) })
	os.write_file('work_v/config.txt', updated) or { panic(err) }
	println(os.read_file('work_v/config.txt') or { panic(err) })
	remove_work()
}
