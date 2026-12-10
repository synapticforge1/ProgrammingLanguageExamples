# Rosetta Code: Wordiff - https://rosettacode.org/wiki/Wordiff
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
# -*- coding: utf-8 -*-

import os
import re
from typing import List, Set
from itertools import cycle, islice
from collections import Counter

# File path configuration
SCRIPT_DIR = os.path.dirname(os.path.abspath(__file__))
RSC_DIR = os.path.join(SCRIPT_DIR, 'rsc')
WORDS_FNAME = os.path.join(RSC_DIR, 'words.txt')

# Interactive game, run with a fixed script so the output is the same every time: the players'
# lines and the moves come from SCRIPTED_INPUT instead of the keyboard, and the start word is fixed.
START_WORD = 'boat'
SCRIPTED_INPUT = iter(['alice bob', 'coat', 'cat', 'cart', 'dart', 'dirt', 'dirty', 'dusty'])

def read_line(prompt: str) -> str:
    """Stand-in for input(): print the prompt and the next scripted line, as a terminal would show them."""
    line = next(SCRIPTED_INPUT)
    print(prompt + line)
    return line

word_regexp = re.compile(r'^[a-z]{3,}$')

def load_dictionary(fname: str) -> Set[str]:
    """Return appropriate words from a local dictionary file."""
    if not os.path.exists(fname):
        print(f"File not found: {fname}")
        return set()
    with open(fname, 'r', encoding='utf-8') as f:
        return {lcase for lcase in (word.strip().lower() for word in f)
                if word_regexp.match(lcase)}

def get_players() -> List[str]:
    """Return list of names; default to ['User'] if input is empty."""
    prompt = 'Space separated list of contestants (leave empty for single player): '
    names = read_line(prompt).strip()
    
    if not names:
        # Default to a single user
        return ["User"]
    
    return [n.capitalize() for n in names.split()]

def is_wordiff(wordiffs: List[str], word: str, dic: Set[str], comment=True) -> bool:
    """Check if the word is a valid transition from the previous word."""
    if word not in dic:
        if comment: print('That word is not in my dictionary')
        return False
    if word in wordiffs:
        if comment: print('That word was already used.')
        return False
    
    prev = wordiffs[-1]
    if len(word) < len(prev):
        return is_wordiff_removal(word, prev, comment)
    elif len(word) > len(prev):
        return is_wordiff_insertion(word, prev, comment)
    
    return is_wordiff_change(word, prev, comment)

def is_wordiff_removal(word: str, prev: str, comment=True) -> bool:
    """Check for one-letter removal."""
    ans = word in {prev[:i] + prev[i+1:] for i in range(len(prev))}
    if not ans and comment: 
        print('Word is not derived by removal of one letter.')
    return ans

def is_wordiff_insertion(word: str, prev: str, comment=True) -> bool:
    """Check for one-letter insertion."""
    diff = Counter(word) - Counter(prev)
    if sum(diff.values()) != 1:
        if comment: print('More than one character insertion difference.')
        return False
    
    insert = list(diff.keys())[0] 
    ans = word in {prev[:i] + insert + prev[i:] for i in range(len(prev) + 1)}
    if not ans and comment: 
        print('Word is not derived by insertion of one letter.')
    return ans

def is_wordiff_change(word: str, prev: str, comment=True) -> bool:
    """Check for one-letter change."""
    diffcount = sum(w != p for w, p in zip(word, prev))
    if diffcount != 1:
        if comment: print('More or less than exactly one character changed.')
        return False
    return True

def could_have_got(wordiffs: List[str], dic: Set[str]):
    """Generator for valid alternative words."""
    return (word for word in sorted(dic - set(wordiffs)) 
            if is_wordiff(wordiffs, word, dic, comment=False))

if __name__ == '__main__':
    print("--- WELCOME TO WORDIFF ---")
    print("HOW TO PLAY: Enter a word that changes, adds, or removes exactly ONE letter.")
    print("Example: CAT -> COAT -> BOAT -> BOT")
    print("-" * 26)
    
    print("Initializing dictionary...")
    dic = load_dictionary(WORDS_FNAME)
    
    if not dic:
        print("Dictionary could not be loaded. Please ensure 'rsc/words.txt' exists.")
    else:
        # Filter for 3-4 letter start words
        dic_3_4 = [word for word in dic if len(word) in {3, 4}]
        start = START_WORD
        assert start in dic_3_4
        wordiffs = [start]
        
        players = get_players()
        print(f"\nStarting word: {start}")
        
        for name in cycle(players):
            current_prev = wordiffs[-1]
            word = read_line(f"{name} ({current_prev}): ").strip().lower()
            
            if is_wordiff(wordiffs, word, dic):
                wordiffs.append(word)
            else:
                print(f'\nGAME OVER {name}!')
                suggestions = list(islice(could_have_got(wordiffs, dic), 10))
                if suggestions:
                    print("You could have used:", ', '.join(suggestions))
                break