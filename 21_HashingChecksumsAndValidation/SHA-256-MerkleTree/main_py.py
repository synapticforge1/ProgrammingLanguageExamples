# /// script
# dependencies = [
#     "argh>=0.31.3",
# ]
# ///
# Rosetta Code: SHA-256 Merkle tree - https://rosettacode.org/wiki/SHA-256_Merkle_tree
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.

import argh
import hashlib  
import sys

@argh.arg('filename', nargs='?', default='rsc/title.png')
def main(filename, block_size=1024):
    # Hash the given file; with no argument, the task's rsc/title.png in 1024-byte blocks.
    fin = open(filename, 'rb')
    
    stack = []
    
    try:
        # Read the first block
        block = fin.read(block_size)
        
        while block:
            node = (0, hashlib.sha256(block).digest())
            stack.append(node)

            while len(stack) >= 2 and stack[-2][0] == stack[-1][0]:
                a = stack[-2]
                b = stack[-1]
                l = a[0]
                stack[-2:] = [(l+1, hashlib.sha256(a[1] + b[1]).digest())]

            block = fin.read(block_size)
    finally:
        fin.close()
    
    # Finalize the Merkle Tree
    while len(stack) > 1:
        a = stack[-2]
        b = stack[-1]
        al, bl = a[0], b[0]
        stack[-2:] = [(max(al, bl)+1, hashlib.sha256(a[1] + b[1]).digest())]

    if stack:
        print(stack[0][1].hex())

if __name__ == '__main__':
    argh.dispatch_command(main)
