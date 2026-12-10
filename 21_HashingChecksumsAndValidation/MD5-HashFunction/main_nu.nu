# Rosetta Code: MD5 - https://rosettacode.org/wiki/MD5
# Based on the Rosetta Code Nu solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
let input = 'Hello, World!'
print $"Original Text: ($input)"
print $"MD5 Hash:      ($input | hash md5)"
