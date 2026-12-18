# Rosetta Code: One of n lines in a file - https://rosettacode.org/wiki/One_of_n_lines_in_a_file
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Changed (D29): the shared Park-Miller minstd generator (state starts at 1, state * 48271 mod 2147483647) replaces the language RNG, so every language prints the same counts.

# Park-Miller "minstd" generator, the same in every language: state starts at 1.
state = 1

def randrange(n):
    global state
    if n == 1:
        return 0
    state = state * 48271 % 2147483647
    return state % n

def one_of_n(lines): # lines is any iterable
    choice = None
    for i, line in enumerate(lines):
        if randrange(i+1) == 0:
            choice = line
    return choice

def one_of_n_test(n=10, trials=1000000):
    bins = [0] * n
    if n:
        for i in range(trials):
            bins[one_of_n(range(n))] += 1
    return bins

if __name__=="__main__":
    try:
        range = range
    except: pass
    print(one_of_n_test())
