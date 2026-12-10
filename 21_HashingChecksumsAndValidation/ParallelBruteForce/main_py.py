# Rosetta Code: Parallel brute force - https://rosettacode.org/wiki/Parallel_brute_force
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
import multiprocessing
from hashlib import sha256

h1 = bytes().fromhex("1115dd800feaacefdf481f1f9070374a2a81e27880f187396db67958b207cbad")
h2 = bytes().fromhex("3a7bd3e2360a3d29eea436fcfb7e44c735d117c42d1c1835420b6b9942dd4f1b")
h3 = bytes().fromhex("74e1bb62f8dabb8125a58852b63bdf6eaef667cb56ac7f7cdba6d7305c50a22f")

def brute(firstletterascii: int):
    global h1, h2, h3
    found = []
    letters = bytearray(5)
    letters[0] = firstletterascii
    for letters[1] in range(97, 97 + 26):
        for letters[2] in range(97, 97 + 26):
            for letters[3] in range(97, 97 + 26):
                for letters[4] in range(97, 97 + 26):
                    digest = sha256(letters).digest()
                    if digest == h1 or digest == h2 or digest == h3:
                        password = "".join(chr(x) for x in letters)
                        found.append((password, digest.hex()))
    return found

def main():
    with multiprocessing.Pool() as p:
        results = p.map(brute, range(97, 97 + 26))
    # Print in the task's hash order, not in the order the workers finish.
    matches = {digest: password for found in results for password, digest in found}
    for h in (h1, h2, h3):
        if h.hex() in matches:
            print(matches[h.hex()] + " => " + h.hex())

if __name__ == "__main__":
    main()
