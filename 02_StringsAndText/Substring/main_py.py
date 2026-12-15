# Rosetta Code: Substring - https://rosettacode.org/wiki/Substring
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Rosetta Code: Substring - https://rosettacode.org/wiki/Substring
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
s = 'abcdefgh'
n, m, char, chars = 2, 3, 'd', 'cd'
# starting from n=2 characters in and m=3 in length;
print(s[n-1:n+m-1])     # 'bcd'
# starting from n characters in, up to the end of the string;
print(s[n-1:])          # 'bcdefgh'
# whole string minus last character;
print(s[:-1])           # 'abcdefg'
# starting from a known character char="d" within the string and of m length;
indx = s.index(char)
print(s[indx:indx+m])   # 'def'
# starting from a known substring chars="cd" within the string and of m length. 
indx = s.index(chars)
print(s[indx:indx+m])   # 'cde'

