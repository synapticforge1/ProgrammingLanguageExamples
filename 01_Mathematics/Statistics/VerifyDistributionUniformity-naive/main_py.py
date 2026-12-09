import random

def dice5():
    return 1 + random.randint(0, 4)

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