// Rosetta Code: Validate International Securities Identification Number - https://rosettacode.org/wiki/Validate_International_Securities_Identification_Number
// Adapted from the Rosetta Code V solution (GFDL 1.3), updated for the current V toolchain (byte values instead of String.int, which made the RC version report valid ISINs as invalid). See ATTRIBUTION.md.
import regex

const inc = [
	[0, 1, 2, 3, 4, 5, 6, 7, 8, 9],
	[0, 2, 4, 6, 8, 1, 3, 5, 7, 9],
]

fn valid_isin(n string) bool {
	mut r, _, _ := regex.regex_base('^[A-Z]{2}[A-Z0-9]{9}\\d$')
	if !r.matches_string(n) {
		return false
	}
	mut sum := 0
	mut p := 0
	for i := 10; i >= 0; i-- {
		p = 1 - p
		mut d := int(n[i])
		if d < int(`A`) {
			sum += inc[p][d - int(`0`)]
		} else {
			d -= int(`A`)
			sum += inc[p][d % 10]
			p = 1 - p
			sum += inc[p][d / 10 + 1]
		}
	}
	sum += int(n[11]) - int(`0`)
	return sum % 10 == 0
}

fn main() {
	tests := ['US0378331005', 'US0373831005', 'U50378331005', 'US03378331005', 'AU0000XVGZA3',
		'AU0000VXGZA3', 'FR0000988040']
	mut shown := []string{}
	for t in tests {
		shown << if valid_isin(t) { 'True' } else { 'False' }
	}
	println('[' + shown.join(', ') + ']')
}
