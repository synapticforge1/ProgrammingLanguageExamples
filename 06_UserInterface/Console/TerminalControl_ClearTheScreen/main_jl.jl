# Rosetta Code: Terminal control/Clear the screen - https://rosettacode.org/wiki/Terminal_control/Clear_the_screen
# Adapted from the Rosetta Code Julia solution (GFDL 1.3) (D65: print without newline, plus cursor-home). See ATTRIBUTION.md.
print("\33[2J\33[H")
