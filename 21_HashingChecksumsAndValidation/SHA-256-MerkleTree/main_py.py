# /// script
# dependencies = [
#     "argh>=0.31.3",
# ]
# ///

import argh
import hashlib  
import sys
import io

@argh.arg('filename', nargs='?', default=None)
def main(filename, block_size=1024*1024):
    # If a filename is provided, open it. 
    # Otherwise, use the default string immediately.
    if filename:
        fin = open(filename, 'rb')
    else: 
        default_text = "God is good ... all the time"
        fin = io.BytesIO(default_text.encode('utf-8'))
    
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
        # Only close if it was an actual file
        if filename:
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