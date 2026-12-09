// Rosetta Code: Test a function - https://rosettacode.org/wiki/Test_a_function
// Adapted from the Rosetta Code Kotlin solution (GFDL 1.3), updated to use check() (assert is off unless the JVM runs with -ea) and the shared test data. See ATTRIBUTION.md.
// The task asks for a well-known test library; this collection uses plain asserts in one runnable file (D14).

fun isPalindrome(s: String) = (s == s.reversed())

fun main() {
    val testCases = listOf("" to true, "a" to true, "aa" to true, "baa" to false, "baab" to true,
        "ba_ab" to true, "ba_ ab" to false, "ba _ ab" to true, "abab" to false)
    for ((testCase, expected) in testCases) {
        check(isPalindrome(testCase) == expected) { "isPalindrome(\"$testCase\") should be $expected" }
    }
    val x = "ab".repeat(1 shl 15)
    check(x.length == 65536) { "length of x is ${x.length}, expected 65536" }
    val longPalindrome = x + x.reversed()
    check(isPalindrome(longPalindrome)) { "the long palindrome was not recognised" }
    check(longPalindrome.length == 131072) { "length is ${longPalindrome.length}, expected 131072" }
    println("All tests passed!")
}
