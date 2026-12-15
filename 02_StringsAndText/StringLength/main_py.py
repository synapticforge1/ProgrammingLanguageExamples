# Rosetta Code: String length - https://rosettacode.org/wiki/String_length
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Changed (D48): prints the byte and character lengths of three strings (was: the byte length of "Hello, World!" only).
import sys

if __name__=="__main__":
    sys.stdout.reconfigure(encoding="utf-8")
    for s in ("Hello, World!", "møøse", "𝔘𝔫𝔦𝔠𝔬𝔡𝔢"):
        print(f"{s}: {len(s.encode('utf-8'))} bytes, {len(s)} characters")
    # 13/13, 7/5, 28/7
