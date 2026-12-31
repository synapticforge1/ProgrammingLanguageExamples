# Rosetta Code: Infinity - https://rosettacode.org/wiki/Infinity
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Changed: prints booleans in lower case (true/false), the same lines every language prints.
import math

def main():
    p = float('inf')  # +∞
    print(str(math.isinf(p)).lower())  # true
    print(str(math.isfinite(p)).lower())  # false
    print(f"{str(p < 0).lower()} {str(p > 0).lower()}")  # false true

    n = float('-inf')  # -∞
    print(str(math.isinf(n)).lower())  # true
    print(str(math.isfinite(n)).lower())  # false
    print(f"{str(n < 0).lower()} {str(n > 0).lower()}")  # true false

if __name__ == "__main__":
    main()

