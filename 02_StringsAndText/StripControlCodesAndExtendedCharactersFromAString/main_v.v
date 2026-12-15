// Rosetta Code: Strip control codes and extended characters from a string - https://rosettacode.org/wiki/Strip_control_codes_and_extended_characters_from_a_string
// Based on the Rosetta Code V (Vlang) solution (GFDL 1.3), adapted to the shared test data (the upper bound is 127, so DEL is stripped too; stripped_ctl is added for the controls-only result). See ATTRIBUTION.md.
fn main() {
	println(stripped_ctl("\ba\x00b\n\rc\fdÃ"))
	println(stripped("\ba\x00b\n\rc\fdÃ"))
}

fn stripped(source string) string {
	mut result := ''
	for value in source	{if value > 31 && value < 127 {result += value.ascii_str()}}
	return result
}

fn stripped_ctl(source string) string {
	mut result := ''
	for value in source.runes() {if value > 31 && value != 127 {result += value.str()}}
	return result
}
