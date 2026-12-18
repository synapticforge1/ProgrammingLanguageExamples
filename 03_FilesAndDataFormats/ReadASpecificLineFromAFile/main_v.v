// Rosetta Code: Read a specific line from a file - https://rosettacode.org/wiki/Read_a_specific_line_from_a_file
// Based on the Rosetta Code V solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import os

fn main() {
	file := "rsc/input.txt"
	mut content_arr := []string{}
	mut line_7 :=""

	if os.is_file(file) {content_arr << os.read_lines(file) or {println("Error: not read") exit(1)}}
	else {println("File 'input.txt' not found.") exit(1)}
	if content_arr.len < 7 {println("There are only ${content_arr.len} lines in the file") exit(1)}
	else {line_7 = content_arr[6].trim_space()}
	if line_7.is_blank() {println("The seventh line is empty") exit(1)}
	else {println("The seventh line is : ${line_7}")}
}
