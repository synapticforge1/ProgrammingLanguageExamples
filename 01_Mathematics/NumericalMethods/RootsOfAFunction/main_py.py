# Rosetta Code: Roots of a function - https://rosettacode.org/wiki/Roots_of_a_function
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
if __name__=="__main__":
    f = lambda x: x * x * x - 3 * x * x + 2 * x

    step = 0.001 # Smaller step values produce more accurate and precise results
    start = -1
    stop = 3

    sign = f(start) > 0

    x = start
    while x <= stop:
        value = f(x)

        if value == 0:
            # We hit a root
            print(f"Root found at {x:e}")
        elif (value > 0) != sign:
            # We passed a root
            print(f"Root found near {x:e}")

        # Update our sign
        sign = value > 0

        x += step