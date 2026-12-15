# Rosetta Code: Unix/ls - https://rosettacode.org/wiki/Unix/ls
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
import os
print('\n'.join(sorted(os.listdir('.'))))
