# Rosetta Code: Terminal control/Clear the screen - https://rosettacode.org/wiki/Terminal_control/Clear_the_screen
# Adapted from the Rosetta Code Nu solution (GFDL 1.3) (D65: ANSI codes instead of clear -a). See ATTRIBUTION.md.
print -n $"(char -u "1b")[2J(char -u "1b")[H"
