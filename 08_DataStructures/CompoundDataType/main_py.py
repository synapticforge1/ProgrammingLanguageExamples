# Rosetta Code: Compound data type - https://rosettacode.org/wiki/Compound_data_type
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
class Point:
    def __init__(self, x, y):
        self.x = x
        self.y = y

if __name__ == "__main__":
    p = Point(1.0, 2.5)
    print(f"x={p.x}, y={p.y}")