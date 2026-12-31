# Rosetta Code: Verify distribution uniformity/Naive - https://rosettacode.org/wiki/Verify_distribution_uniformity/Naive
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Changed (D29): the dice come from the shared minstd generator (state starts at 1, state = state * 48271 mod 2147483647, face = 1 + the whole part of state * 5 / 2147483647), one state for both runs, instead of random.randint.
M = 2147483647
state = 1

def dice5():
    global state
    state = state * 48271 % M
    return 1 + state * 5 // M

def checkDist(gen, nRepeats, tolerance=0.5):
    occurs = {}
    for _ in range(nRepeats):
        d = gen()
        occurs[d] = occurs.get(d, 0) + 1
    
    expected = nRepeats // len(occurs)
    maxError = int(expected * tolerance / 100.0)
    print(f"Repetitions = {nRepeats}, Expected = {expected}")
    print(f"Tolerance = {tolerance}%, Max Error = {maxError}\n")
    print("Integer   Occurrences   Error  Acceptable")
    f = "  {:d}        {:5d}      {:5d}     {:s}"
    allAcceptable = True
    for k in sorted(occurs.keys()):
        v = occurs[k]
        error = abs(v - expected)
        acceptable = "Yes" if error <= maxError else "No"
        if acceptable == "No":
            allAcceptable = False
        print(f.format(k, v, error, acceptable))
    
    print(f"\nAcceptable overall: {'Yes' if allAcceptable else 'No'}")

if __name__ == "__main__":
    checkDist(dice5, 1_000_000)
    print()
    checkDist(dice5, 100_000)