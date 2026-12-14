# Rosetta Code: Caesar cipher - https://rosettacode.org/wiki/Caesar_cipher
# Based on the Rosetta Code Python solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import string
def caesar(s, k = 13, decode = False, *, memo={}):
  if decode: k = 26 - k
  k = k % 26
  table = memo.get(k)
  if table is None:
    table = memo[k] = str.maketrans(
                        string.ascii_uppercase + string.ascii_lowercase,
                        string.ascii_uppercase[k:] + string.ascii_uppercase[:k] +
                        string.ascii_lowercase[k:] + string.ascii_lowercase[:k])
  return s.translate(table)

# The task's own example: key 2 encrypts "HI" to "JK", key 20 encrypts it to "BC".
print(caesar("HI", 2))
print(caesar("HI", 20))

msg = "The quick brown fox jumped over the lazy dogs"
print(msg)
enc = caesar(msg, 11)
print(enc)
print(caesar(enc, 11, decode = True))
