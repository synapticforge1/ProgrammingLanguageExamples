// Rosetta Code: Test a function - https://rosettacode.org/wiki/Test_a_function
// Based on the Rosetta Code D solution (GFDL 1.3), adapted to the shared test data, with isPalindrome defined (the RC code only declares the unittest) and the asserts run from main. See ATTRIBUTION.md.
import std.stdio;
import std.range : retro;
import std.algorithm : equal, reverse;
import std.array : replicate;

bool isPalindrome(string s) {
    return s.equal(s.retro);
}

unittest {
    assert(isPalindrome("racecar"));
    assert(isPalindrome("bob"));
    assert(!isPalindrome("alice"));
}

void main() {
    assert(isPalindrome(""));
    assert(isPalindrome("a"));
    assert(isPalindrome("aa"));
    assert(!isPalindrome("baa"));
    assert(isPalindrome("baab"));
    assert(isPalindrome("ba_ab"));
    assert(!isPalindrome("ba_ ab"));
    assert(isPalindrome("ba _ ab"));
    assert(!isPalindrome("abab"));

    string x = "ab".replicate(1 << 15);
    assert(x.length == 65536);
    char[] r = x.dup;
    r.reverse();
    string longPalindrome = x ~ r.idup;
    assert(isPalindrome(longPalindrome));
    assert(longPalindrome.length == 131072);

    writeln("All tests passed!");
}
