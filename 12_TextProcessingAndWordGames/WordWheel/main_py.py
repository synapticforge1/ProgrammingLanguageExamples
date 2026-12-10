# Rosetta Code: Word wheel - https://rosettacode.org/wiki/Word_wheel
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
import os
from collections import Counter
from pathlib import Path

GRID = """
N 	D 	E
O 	K 	G
E 	L 	W
"""

def getwords():
    """Return lowercased words of 3 to 9 characters from the local rsc folder."""
    # Construct path to rsc/unixdict.txt relative to current working directory
    file_path = Path.cwd() / 'rsc' / 'unixdict.txt'
    
    try:
        with open(file_path, 'r', encoding='utf-8') as f:
            words = f.read().strip().lower().split()
        return (w for w in words if 2 < len(w) < 10)
    except FileNotFoundError:
        print(f"Error: Could not find 'unixdict.txt' at {file_path}")
        return []

def solve(grid, dictionary):
    gridcount = Counter(grid)
    # The middle character is at index 4 in a 3x3 grid
    mid = grid[4]
    return [word for word in dictionary
            if mid in word and not (Counter(word) - gridcount)]

if __name__ == '__main__':
    chars = ''.join(GRID.strip().lower().split())
    found = solve(chars, dictionary=getwords())
    
    if found:
        print(f"Found {len(found)} words:")
        print('\n'.join(found))
    else:
        print("No words found.")