# Rosetta Code: Terminal control/Preserve screen - https://rosettacode.org/wiki/Terminal_control/Preserve_screen
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
let esc = (char -u "1b")
print $"($esc)[?1049h($esc)[H"
print "Alternate buffer!"

for i in (seq 5 -1 1) {
    print $"Going back in: ($i)"
}

print $"($esc)[?1049l"
