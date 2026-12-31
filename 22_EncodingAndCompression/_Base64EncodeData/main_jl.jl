# Rosetta Code: Base64 encode data - https://rosettacode.org/wiki/Base64_encode_data
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data (reads the saved rsc/favicon.ico instead of downloading it). See ATTRIBUTION.md.
using Base64

file = read("rsc/favicon.ico")
encoded = base64encode(file)
println(encoded)
