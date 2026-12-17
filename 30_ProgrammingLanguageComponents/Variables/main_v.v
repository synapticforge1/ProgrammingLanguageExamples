// Rosetta Code: Variables - https://rosettacode.org/wiki/Variables
// Based on the Rosetta Code V (Vlang) solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
type Example1 = int | string

fn show(example1 Example1, example2 f64, example3 bool, example4 string) {
	e1 := match example1 {
		int { example1.str() }
		string { example1 }
	}
	b := if example3 { 'True' } else { 'False' }
	println('${e1} ${example2.str()} ${b} ${example4}')
}

fn main() {
	mut example1 := Example1(3) // RC: mut age := 20
	example2 := 3.0 // RC: name := 'Bob'
	example3 := true
	example4 := 'hello'
	show(example1, example2, example3, example4)

	example1 = 'goodbye' // RC: age = 21  (a sum type lets the variable change type)
	show(example1, example2, example3, example4)
}
