// Rosetta Code: Terminal control/Clear the screen - https://rosettacode.org/wiki/Terminal_control/Clear_the_screen
// Transliterated from main_c.c (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
void main() {
    print("\x1b[2J\x1b[H");
}
