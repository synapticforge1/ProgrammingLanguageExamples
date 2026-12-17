# Rosetta Code: Terminal control/Preserve screen - https://rosettacode.org/wiki/Terminal_control/Preserve_screen
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Changed (D65): the one-second sleeps are removed (no waits); the escape bytes and countdown lines are unchanged.
print("\033[?1049h\033[H")
print("Alternate buffer!")

for i in range(5, 0, -1):
    print("Going back in:", i)

print("\033[?1049l")
