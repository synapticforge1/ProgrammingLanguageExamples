# Rosetta Code: String length - https://rosettacode.org/wiki/String_length
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
for s in ["Hello, World!", "møøse", "𝔘𝔫𝔦𝔠𝔬𝔡𝔢"] {
    let bytes = ($s | encode utf8 | length)
    let chars = ($s | split chars --code-points | length)
    print $"($s): ($bytes) bytes, ($chars) characters"
}
