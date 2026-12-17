# Rosetta Code: Stack traces - https://rosettacode.org/wiki/Stack_traces
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Changed: the trace goes to stdout (traceback.print_stack writes to stderr) and shows base file names only, so no machine path is printed. The frames are Python's own, unfiltered.
import os
import sys
import traceback

def f(): return g()
def g():
    stack = traceback.extract_stack()
    for frame in stack: frame.filename = os.path.basename(frame.filename)
    traceback.print_list(stack, file=sys.stdout)

print(f())
