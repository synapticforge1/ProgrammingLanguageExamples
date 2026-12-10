# Rosetta Code: Letter frequency - https://rosettacode.org/wiki/Letter_frequency
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
import string,sys
import os

if hasattr(string, 'ascii_lowercase'):
    letters = string.ascii_lowercase       # Python 2.2 and later
else:
    letters = string.lowercase             # Earlier versions
offset = ord('a')

def countletters(file_handle):
    """Traverse a file and compute the number of occurences of each letter
    return results as a simple 26 element list of integers."""
    results = [0] * len(letters)
    for line in file_handle:
        for char in line:
            char = char.lower()
            if char in letters:
                results[ord(char) - offset] += 1
                # Ordinal minus ordinal of 'a' of any lowercase ASCII letter -> 0..25
    return results

if __name__ == "__main__":
    cwd = os.path.dirname(os.path.abspath(__file__))
    sourcedata = open(cwd + "/rsc/unixdict.txt")
    lettercounts = countletters(sourcedata)
    for i in range(len(lettercounts)):
        print ("%s=%d" % (chr(i + ord('a')), lettercounts[i]),)