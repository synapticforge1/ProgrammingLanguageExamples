# Rosetta Code: Test a function - https://rosettacode.org/wiki/Test_a_function
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
def is_palindrome(s: str) -> bool:
    return s == s[::-1]

def _test() -> None:
    # Python's built-in assert statement can be used for testing
    test_cases = [
        ('', True),
        ('a', True),
        ('aa', True),
        ('baa', False),
        ('baab', True),
        ('ba_ab', True),
        ('ba_ ab', False),
        ('ba _ ab', True),
        ('abab', False),
    ]

    for input_str, expected in test_cases:
        result = is_palindrome(input_str)
        assert result == expected, f"is_palindrome('{input_str}') returned {result}, expected {expected}"

    # Additional tests
    x = 'ab' * (2**15)
    assert len(x) == 65536, f"Length of x is {len(x)}, expected 65536"

    x_reversed = x[::-1]
    long_palindrome = x + x_reversed
    assert is_palindrome(long_palindrome), f"is_palindrome failed for long palindrome of length {len(long_palindrome)}"
    assert len(long_palindrome) == 131072, f"Length of long palindrome is {len(long_palindrome)}, expected 131072"

    print('All tests passed!')

if __name__ == '__main__':
    _test()

