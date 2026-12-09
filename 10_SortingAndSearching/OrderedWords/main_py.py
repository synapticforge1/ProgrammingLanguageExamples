# Rosetta Code: Ordered words - https://rosettacode.org/wiki/Ordered_words
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
'''The longest ordered words in a list'''

from functools import reduce
from operator import le
import os

# longestOrds :: [String] -> [String]
def longestOrds(ws):
    '''The longest ordered words in a given list.'''
    return reduce(triage, ws, (0, []))[1]

# triage :: (Int, [String]) -> String -> (Int, [String])
def triage(nxs, w):
    '''The maximum length seen for an ordered word,
       and the ordered words of this length seen so far.
    '''
    n, xs = nxs
    lng = len(w)
    if ordered(w):
        if lng > n:
            return (lng, [w])
        elif lng == n:
            return (n, xs + [w])
    return nxs

# ordered :: String -> Bool
def ordered(w):
    '''True if the word w is ordered.'''
    # Handles empty strings and single characters naturally
    return all(map(le, w, w[1:]))

# ------------------------- TEST -------------------------
if __name__ == '__main__':
    # Path to the local file
    file_path = os.path.join('rsc', 'unixdict.txt')
    
    try:
        with open(file_path, 'r', encoding='utf-8') as f:
            words = f.read().split()
            print('\n'.join(longestOrds(words)))
    except FileNotFoundError:
        print(f"Error: Could not find the file at {file_path}")