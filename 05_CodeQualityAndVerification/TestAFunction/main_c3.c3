// Rosetta Code: Test a function - https://rosettacode.org/wiki/Test_a_function
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;

fn bool is_palindrome(String s)
{
    usz n = s.len;
    for (usz i = 0; i < n / 2; i++)
    {
        if (s[i] != s[n - 1 - i]) return false;
    }
    return true;
}

fn void main()
{
    assert(is_palindrome(""));
    assert(is_palindrome("a"));
    assert(is_palindrome("aa"));
    assert(!is_palindrome("baa"));
    assert(is_palindrome("baab"));
    assert(is_palindrome("ba_ab"));
    assert(!is_palindrome("ba_ ab"));
    assert(is_palindrome("ba _ ab"));
    assert(!is_palindrome("abab"));

    char[] x = mem::new_array(char, 65536);
    char[] long_palindrome = mem::new_array(char, 131072);
    for (usz i = 0; i < 1 << 15; i++)
    {
        x[2 * i] = 'a';
        x[2 * i + 1] = 'b';
    }
    assert(x.len == 65536);
    for (usz i = 0; i < 65536; i++)
    {
        long_palindrome[i] = x[i];
        long_palindrome[65536 + i] = x[65535 - i];
    }
    assert(is_palindrome((String)long_palindrome));
    assert(long_palindrome.len == 131072);

    io::printn("All tests passed!");
}
