// Rosetta Code: Read a file line by line - https://rosettacode.org/wiki/Read_a_file_line_by_line
// Based on the Rosetta Code V (Vlang) solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import os

fn main() {
	file := 'rsc/input.txt'
	mut content_arr := []string{}

	if os.is_file(file) == true {
		content_arr << os.read_lines(file) or {
			println('Error: can not read')
			exit(1)
		}
	}
	else {
		println('Error: can not find file')
		exit(1)
	}

	for content in content_arr {
		if content != '' {
			println(content.trim_space())
		}
	}
}
