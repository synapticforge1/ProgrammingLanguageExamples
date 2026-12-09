# Rosetta Code: Test a function - https://rosettacode.org/wiki/Test_a_function
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
# Uses Julia's standard Test library; @test is silent on success and stops the program on failure.
using Test

palindrome(s) = s == reverse(s)

@test palindrome("")
@test palindrome("a")
@test palindrome("aa")
@test !palindrome("baa")
@test palindrome("baab")
@test palindrome("ba_ab")
@test !palindrome("ba_ ab")
@test palindrome("ba _ ab")
@test !palindrome("abab")

x = "ab"^(2^15)
@test length(x) == 65536
xreversed = reverse(x)
@test palindrome(x * xreversed)
@test length(x * xreversed) == 131072

println("All tests passed!")
