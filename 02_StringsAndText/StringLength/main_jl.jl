# Rosetta Code: String length - https://rosettacode.org/wiki/String_length
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
for s in ("Hello, World!", "møøse", "𝔘𝔫𝔦𝔠𝔬𝔡𝔢")
    println(s, ": ", sizeof(s), " bytes, ", length(s), " characters")
end
