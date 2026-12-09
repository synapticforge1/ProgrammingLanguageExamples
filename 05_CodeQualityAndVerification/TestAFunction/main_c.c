// Rosetta Code: Test a function - https://rosettacode.org/wiki/Test_a_function
// Based on the Rosetta Code C solution (GFDL 1.3), adapted to the shared test data, with IsPalindrome defined (the RC code only declares it). See ATTRIBUTION.md.
#include <assert.h>
#include <stdio.h>
#include <string.h>

int IsPalindrome(char *Str)
{
    size_t n = strlen(Str);
    for (size_t i = 0; i < n / 2; i++)
        if (Str[i] != Str[n - 1 - i]) return 0;
    return 1;
}

static char x[65536 + 1], long_palindrome[131072 + 1];

int main()
{
    assert(IsPalindrome(""));
    assert(IsPalindrome("a"));
    assert(IsPalindrome("aa"));
    assert(!IsPalindrome("baa"));
    assert(IsPalindrome("baab"));
    assert(IsPalindrome("ba_ab"));
    assert(!IsPalindrome("ba_ ab"));
    assert(IsPalindrome("ba _ ab"));
    assert(!IsPalindrome("abab"));

    for (int i = 0; i < 1 << 15; i++) memcpy(x + 2 * i, "ab", 2);
    assert(strlen(x) == 65536);
    memcpy(long_palindrome, x, 65536);
    for (int i = 0; i < 65536; i++) long_palindrome[65536 + i] = x[65535 - i];
    assert(IsPalindrome(long_palindrome));
    assert(strlen(long_palindrome) == 131072);

    printf("All tests passed!\n");
}
