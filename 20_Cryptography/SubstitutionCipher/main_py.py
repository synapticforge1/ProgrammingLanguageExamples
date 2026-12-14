# Rosetta Code: Substitution cipher - https://rosettacode.org/wiki/Substitution_cipher
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Changed (D18): the random key is now a fixed shuffle made with the minstd generator (start 1, state = state * 48271 mod 2147483647).
from string import printable


def minstd_shuffle(chars):
    chars = list(chars)
    state = 1
    for i in range(len(chars) - 1, 0, -1):
        state = state * 48271 % 2147483647
        j = state % (i + 1)
        chars[i], chars[j] = chars[j], chars[i]
    return ''.join(chars)


EXAMPLE_KEY = minstd_shuffle(printable)

def encode(plaintext, key):
    return ''.join(key[printable.index(char)] for char in plaintext)

def decode(plaintext, key):
    return ''.join(printable[key.index(char)] for char in plaintext)

original = "A simple example."
encoded = encode(original, EXAMPLE_KEY)
decoded = decode(encoded, EXAMPLE_KEY)
print("""The original is: {}
Encoding it with the key: {}
Gives: {}
Decoding it by the same key gives: {}""".format(
    original, EXAMPLE_KEY, encoded, decoded))
