# Rosetta Code: Terminal control/Hiding the cursor - https://rosettacode.org/wiki/Terminal_control/Hiding_the_cursor
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to D65 (no prompt, no sleep). See ATTRIBUTION.md.
const ESC = "\u001B" # escape code
print("$ESC[?25l\n")  # hide the cursor
print("$ESC[?25h\n")  # visible again
