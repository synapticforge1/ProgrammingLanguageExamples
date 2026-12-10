# Rosetta Code: SHA-256 - https://rosettacode.org/wiki/SHA-256
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
import hashlib
print(hashlib.sha256( "Rosetta code".encode() ).hexdigest())
#'764faf5c61ac315f1497f9dfa542713965b785e5cc2f707d6468d7d1124cdfcf'