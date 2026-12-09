// Rosetta Code: Test a function - https://rosettacode.org/wiki/Test_a_function
// Transliterated from main_py.py (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// The task asks for a well-known test library; this collection uses plain asserts in one runnable file (D14).
bool is_palindrome(string s) {
    return s == s.reverse();
}

struct TestCase {
    public string input;
    public bool expected;
}

void main() {
    TestCase[] test_cases = {
        {"", true}, {"a", true}, {"aa", true}, {"baa", false}, {"baab", true},
        {"ba_ab", true}, {"ba_ ab", false}, {"ba _ ab", true}, {"abab", false}
    };
    foreach (var tc in test_cases) {
        assert (is_palindrome(tc.input) == tc.expected);
    }

    var sb = new StringBuilder();
    for (int i = 0; i < (1 << 15); i++) sb.append("ab");
    string x = sb.str;
    assert (x.length == 65536);
    string long_palindrome = x + x.reverse();
    assert (is_palindrome(long_palindrome));
    assert (long_palindrome.length == 131072);

    print("All tests passed!\n");
}
