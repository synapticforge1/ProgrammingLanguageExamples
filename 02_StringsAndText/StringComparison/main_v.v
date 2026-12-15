// Rosetta Code: String comparison - https://rosettacode.org/wiki/String_comparison
// Based on the Rosetta Code V solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
fn show[T](v T) string {
	$if T is string {
		return "'${v}'"
	} $else {
		return '${v}'
	}
}

fn compare[T](a T, b T) {
	println('')
	if a < b {
		println('${show(a)} is strictly less than ${show(b)}')
	}
	if a <= b {
		println('${show(a)} is less than or equal to ${show(b)}')
	}
	if a > b {
		println('${show(a)} is strictly greater than ${show(b)}')
	}
	if a >= b {
		println('${show(a)} is greater than or equal to ${show(b)}')
	}
	if a == b {
		println('${show(a)} is equal to ${show(b)}')
	}
	if a != b {
		println('${show(a)} is not equal to ${show(b)}')
	}
}

fn main() {
	compare('YUP', 'YUP')
	compare('BALL', 'BELL')
	compare('24', '123')
	compare(24, 123)
	compare(5, 5)
}
