# Rosetta Code: Walk a directory/Non-recursively - https://rosettacode.org/wiki/Walk_a_directory/Non-recursively
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Changed (D82): walks the committed fixture folder rsc instead of /foo/bar, and sorts the names (directory order is not fixed).
import os
for filename in sorted(os.listdir('rsc')):
    if filename.endswith('.mp3'):
        print(filename)
