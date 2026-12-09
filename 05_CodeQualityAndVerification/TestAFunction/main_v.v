// Rosetta Code: Test a function - https://rosettacode.org/wiki/Test_a_function
// Transliterated from main_py.py (Rosetta Code has no V solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// The task asks for a well-known test library; this collection uses plain asserts in one runnable file (D14).
fn is_palindrome(s string) bool {
	return s == s.reverse()
}

fn main() {
	test_cases := [
		TestCase{'', true}, TestCase{'a', true}, TestCase{'aa', true}, TestCase{'baa', false},
		TestCase{'baab', true}, TestCase{'ba_ab', true}, TestCase{'ba_ ab', false},
		TestCase{'ba _ ab', true}, TestCase{'abab', false},
	]
	for tc in test_cases {
		assert is_palindrome(tc.input) == tc.expected
	}

	x := 'ab'.repeat(1 << 15)
	assert x.len == 65536
	long_palindrome := x + x.reverse()
	assert is_palindrome(long_palindrome)
	assert long_palindrome.len == 131072

	println('All tests passed!')
}

struct TestCase {
	input    string
	expected bool
}
