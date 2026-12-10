# Rosetta Code: Anagrams - https://rosettacode.org/wiki/Anagrams
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
import os
from collections import defaultdict

if __name__ == "__main__":
    # Get the directory where the script is located
    script_dir = os.path.dirname(__file__)
    # Combine the directory with the filename
    file_path = os.path.join(script_dir, 'rsc','unixdict.txt')

    anagram = defaultdict(list)

    try:
        # Open the local file
        with open(file_path, 'r') as f:
            # Read lines and strip whitespace/newlines
            words = [line.strip() for line in f]

        for word in words:
            # Use the word string directly as the key
            anagram[tuple(sorted(word))].append(word)

        if not anagram:
            print("No words found in the file.")
        else:
            # Find the maximum number of anagrams
            count = max(len(ana) for ana in anagram.values())
            
            # Print groups that match the maximum count
            for ana in anagram.values():
                if len(ana) >= count:
                    print(ana)
                    
    except FileNotFoundError:
        print(f"Error: The file 'unixdict.txt' was not found in {script_dir}")