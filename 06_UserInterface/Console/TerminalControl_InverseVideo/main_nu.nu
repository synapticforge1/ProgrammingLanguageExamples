# Rosetta Code: Terminal control/Inverse video - https://rosettacode.org/wiki/Terminal_control/Inverse_video
# Adapted from the Rosetta Code Nu solution (GFDL 1.3), updated for the shared output (D65: the same ANSI bytes as every language; ansi reset would print ESC[0m). See ATTRIBUTION.md.
print $"(char -u '1b')[7mReversed(char -u '1b')[m Normal"
