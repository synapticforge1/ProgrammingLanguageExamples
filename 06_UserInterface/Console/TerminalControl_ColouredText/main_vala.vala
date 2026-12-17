// Rosetta Code: Terminal control/Coloured text - https://rosettacode.org/wiki/Terminal_control/Coloured_text
// Transliterated from main_py.py (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// D65: raw ANSI codes. NO_COLOR (which verify sets) is ignored on purpose: the task is to write colour codes.
const string ESC = "\x1b[";
const string RESET = "\x1b[0m";

void line(string codes, string text) {
    print("%s%s%s\n", codes, text, RESET);
}

void main() {
    line(ESC + "31m", "FATAL ERROR! Cannot write to /boot/vmlinuz-3.2.0-33-generic");
    line(ESC + "44m" + ESC + "33m", "What a cute console!");
    line("", "This is an " + ESC + "1m" + "important" + ESC + "22m" + " word");
    line(ESC + "33m", "Rosetta Code!");
    line(ESC + "36m", "Rosetta Code!");
    line(ESC + "32m", "Rosetta Code!");
    line(ESC + "35m", "Rosetta Code!");
    line(ESC + "43m" + ESC + "34m" + ESC + "1m", string.nfill(40, ' ') + " == Good Bye!");
}
