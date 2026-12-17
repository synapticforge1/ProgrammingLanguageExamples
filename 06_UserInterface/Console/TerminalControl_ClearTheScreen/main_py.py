# Rosetta Code: Terminal control/Clear the screen - https://rosettacode.org/wiki/Terminal_control/Clear_the_screen
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Changed (D65): writes the ANSI clear-screen and cursor-home codes instead of running os.system("clear"), so the bytes are the same in every language and verify can compare them.
import sys

sys.stdout.write("\033[2J\033[H")
