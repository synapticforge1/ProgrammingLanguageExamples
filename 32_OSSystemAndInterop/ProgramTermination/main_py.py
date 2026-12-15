# Rosetta Code: Program termination - https://rosettacode.org/wiki/Program_termination
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Changed (D41): defines problem, prints, registers an atexit cleanup and exits with status 0 instead of 1.
import atexit
import sys

problem = True
atexit.register(lambda: print("Cleanup: exit handler ran"))
print("The program is running")
if problem:
    print("A problem occurred: exiting early with status 0")
    sys.exit(0)
print("This line won't be printed")
