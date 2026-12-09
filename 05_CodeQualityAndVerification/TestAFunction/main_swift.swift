// Rosetta Code: Test a function - https://rosettacode.org/wiki/Test_a_function
// Adapted from the Rosetta Code Swift solution (GFDL 1.3), updated to run as one program with plain asserts instead of XCTest (not available outside Xcode on this machine) (D14). See ATTRIBUTION.md. The test data is main_py.py's.
// XCTAssert is replaced by a function of the same shape built on precondition, which -O builds still check.

func isPalindrome(_ s: String) -> Bool {
    return s == String(s.reversed())
}

func XCTAssert(_ expression: Bool, _ message: String) {
    precondition(expression, message)
}

func testPalindrome() {
    XCTAssert(isPalindrome(""), "Pass")
    XCTAssert(isPalindrome("a"), "Pass")
    XCTAssert(isPalindrome("aa"), "Pass")
    XCTAssert(!isPalindrome("baa"), "Pass")
    XCTAssert(isPalindrome("baab"), "Pass")
    XCTAssert(isPalindrome("ba_ab"), "Pass")
    XCTAssert(!isPalindrome("ba_ ab"), "Pass")
    XCTAssert(isPalindrome("ba _ ab"), "Pass")
    XCTAssert(!isPalindrome("abab"), "Pass")
    let x = String(repeating: "ab", count: 1 << 15)
    XCTAssert(x.count == 65536, "Pass")
    let longPalindrome = x + String(x.reversed())
    XCTAssert(isPalindrome(longPalindrome), "Pass")
    XCTAssert(longPalindrome.count == 131072, "Pass")
}

testPalindrome()
print("All tests passed!")
