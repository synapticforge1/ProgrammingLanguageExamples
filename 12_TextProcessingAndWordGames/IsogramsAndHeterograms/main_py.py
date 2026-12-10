# Rosetta Code: Isograms and heterograms - https://rosettacode.org/wiki/Isograms_and_heterograms
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
from collections import Counter
import os

# Reading lines from file
cwd = os.path.dirname(os.path.abspath(__file__))
with open(cwd + "/rsc/unixdict.txt", "r") as file:
    words = [line.strip() for line in file]

# Grouping words by their character count uniqueness
isograms = {}
for word in words:
    char_counts = Counter(word.lower()).values()
    key = next(iter(char_counts)) if len(set(char_counts)) == 1 else None
    if key:
        if key not in isograms:
            isograms[key] = []
        isograms[key].append(word)

# Sorting the isograms
for key in isograms:
    isograms[key].sort(key=lambda word: (-len(word), word))

# Sorting the keys in reverse order
keys = sorted(isograms.keys(), reverse=True)

# Printing the isograms
for k in keys:
    if k > 1:
        print(f"({len(isograms[k])}) {k}-isograms: {isograms[k]}")

# Filtering and printing large heterograms
min_chars = 10
large_heterograms = [word for word in isograms.get(1, []) if len(word) > min_chars]
print(f"\n({len(large_heterograms)}) heterograms with more than {min_chars} chars:")
print(large_heterograms)