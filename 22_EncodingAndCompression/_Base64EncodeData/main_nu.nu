# Rosetta Code: Base64 encode data - https://rosettacode.org/wiki/Base64_encode_data
# Based on the Rosetta Code Nu solution (GFDL 1.3), adapted to the shared test data (reads the saved rsc/favicon.ico instead of fetching it; prints the whole line). See ATTRIBUTION.md.
open --raw rsc/favicon.ico | encode base64
