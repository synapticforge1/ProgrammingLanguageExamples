# Rosetta Code: SHA-1 - https://rosettacode.org/wiki/SHA-1
# Based on the Rosetta Code Python solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import hashlib
h = hashlib.sha1()
h.update(bytes("Ars longa, vita brevis", encoding="ASCII"))
print(h.hexdigest())
# "e640d285242886eb96ab80cbf858389b3df52f43"
