// Rosetta Code: Unicode variable names - https://rosettacode.org/wiki/Unicode_variable_names
// Transliterated from main_go.go (Rosetta Code has no V solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// V identifiers are ASCII only ('invalid character'), so this program names the variable Delta instead of Δ.
fn main() {
	mut delta := 1
	delta++
	println(delta)
}
