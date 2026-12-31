# Rosetta Code: Ackermann function - https://rosettacode.org/wiki/Ackermann_function
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
def ack(m: int, n: int) -> int:
    if m == 0:
        return n + 1
    elif n == 0:
        return ack(m - 1, 1)
    else:
        return ack(m - 1, ack(m, n - 1))

if __name__ == "__main__":
    for m in range(0, 5):
        for n in range(0, 5 - m):
            result = ack(m, n)
            print(f"A({m}, {n}) = {result}")