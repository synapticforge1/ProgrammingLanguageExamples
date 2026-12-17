# Rosetta Code: Substring - https://rosettacode.org/wiki/Substring
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script


def main() raises:
    var s = String("abcdefgh")
    var n = 2
    var m = 3
    var char = String("d")
    var chars = String("cd")
    # starting from n=2 characters in and m=3 in length;
    print(String(s[byte = n - 1 : n + m - 1]))  # 'bcd'
    # starting from n characters in, up to the end of the string;
    print(String(s[byte = n - 1 :]))  # 'bcdefgh'
    # whole string minus last character;
    print(String(s[byte = 0 : s.byte_length() - 1]))  # 'abcdefg'
    # starting from a known character char="d" within the string and of m length;
    var indx = s.find(char)
    print(String(s[byte = indx : indx + m]))  # 'def'
    # starting from a known substring chars="cd" within the string and of m length.
    indx = s.find(chars)
    print(String(s[byte = indx : indx + m]))  # 'cde'
