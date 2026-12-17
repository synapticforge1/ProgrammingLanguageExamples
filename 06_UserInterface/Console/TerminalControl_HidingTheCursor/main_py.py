# Rosetta Code: Terminal control/Hiding the cursor - https://rosettacode.org/wiki/Terminal_control/Hiding_the_cursor
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Changed (D65): the owner's curses calls and sleeps are replaced by the ANSI hide/show cursor codes, with no waits.
print("\x1b[?25l")  # hidden
print("\x1b[?25h")  # shown
