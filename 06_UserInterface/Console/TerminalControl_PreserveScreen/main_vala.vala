// Rosetta Code: Terminal control/Preserve screen - https://rosettacode.org/wiki/Terminal_control/Preserve_screen
// Transliterated from main_c.c (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
void main() {
    print("\x1b[?1049h\x1b[H\n");
    print("Alternate buffer!\n");
    for (int i = 5; i > 0; i--) {
        print("Going back in: %d\n", i);
    }
    print("\x1b[?1049l\n");
}
