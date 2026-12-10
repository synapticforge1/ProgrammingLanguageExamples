# Rosetta Code: SHA-256 - https://rosettacode.org/wiki/SHA-256
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
msg = "Rosetta code"

using SHA
digest = bytes2hex(sha256(msg))

println(digest)
