// Rosetta Code: Reflection/Get source - https://rosettacode.org/wiki/Reflection/Get_source
// Transliterated from main_go.go (Rosetta Code has no V solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// V has no run-time reflection of source text (D73), so the program reads its own source file, main_v.v, finds the
// definition of some_func and prints its name, file, line and source text.
import os

fn some_func() {
	println('some_func called')
}

fn main() {
	text := os.read_file('main_v.v') or {
		println('cannot read the source file')
		return
	}
	mut found := false
	for i, line in text.split('\n') {
		if !found && line.starts_with('fn some_func(') {
			found = true
			println('Name of function : some_func\nName of file     : main_v.v\nLine number      : ${i + 1}\nSource           :')
		}
		if found {
			println(line)
			if line.starts_with('}') {
				break
			}
		}
	}
}
