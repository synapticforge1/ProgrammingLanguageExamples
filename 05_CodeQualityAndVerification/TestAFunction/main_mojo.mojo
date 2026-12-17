# Rosetta Code: Test a function - https://rosettacode.org/wiki/Test_a_function
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
def reverse(s: String) -> String:
    var bytes = List[UInt8]()
    for b in s.as_bytes():
        bytes.append(b)
    var out = List[UInt8]()
    for i in range(len(bytes) - 1, -1, -1):
        out.append(bytes[i])
    return String(unsafe_from_utf8=out)

def is_palindrome(s: String) -> Bool:
    return s == reverse(s)

def check(cond: Bool, msg: String) raises:
    if not cond:
        raise Error(msg)

def main() raises:
    var inputs: List[String] = ["", "a", "aa", "baa", "baab", "ba_ab", "ba_ ab", "ba _ ab", "abab"]
    var expected: List[Bool] = [True, True, True, False, True, True, False, True, False]
    for i in range(len(inputs)):
        check(is_palindrome(inputs[i]) == expected[i], "is_palindrome('" + inputs[i] + "') gave the wrong answer")

    var x = String()
    for _ in range(2**15):
        x += "ab"
    check(x.byte_length() == 65536, "length of x is not 65536")

    var long_palindrome = x + reverse(x)
    check(is_palindrome(long_palindrome), "is_palindrome failed for the long palindrome")
    check(long_palindrome.byte_length() == 131072, "length of long palindrome is not 131072")

    print("All tests passed!")
