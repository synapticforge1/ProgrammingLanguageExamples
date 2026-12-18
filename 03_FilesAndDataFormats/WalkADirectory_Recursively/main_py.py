# Rosetta Code: Walk a directory/Recursively - https://rosettacode.org/wiki/Walk_a_directory/Recursively
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Changed (D82): walks the fixture tree rsc/music instead of / ; os.path.walk (Python 2 only) is replaced by os.walk, and the matches are collected, made relative to the root and sorted so the output is the same on every machine.
from fnmatch import fnmatch
import os, os.path

root = 'rsc/music'
found = []

def collect_fnmatches(pattern, dir, files):
    for filename in files:
        if fnmatch(filename, pattern):
            found.append(os.path.relpath(os.path.join(dir, filename), root).replace(os.sep, '/'))

for dirpath, dirnames, filenames in os.walk(root):
    collect_fnmatches('*.mp3', dirpath, filenames)

for path in sorted(found):
    print(path)
