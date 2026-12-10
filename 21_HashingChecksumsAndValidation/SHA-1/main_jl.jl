# Rosetta Code: SHA-1 - https://rosettacode.org/wiki/SHA-1
# Written for this collection from the task description (the Rosetta Code Julia solution needs the Nettle package; this uses the SHA standard library). Task text: GFDL 1.3. See ATTRIBUTION.md.
using SHA

println(bytes2hex(sha1("Ars longa, vita brevis")))
