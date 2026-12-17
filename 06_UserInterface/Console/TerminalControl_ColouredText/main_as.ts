// Rosetta Code: Terminal control/Coloured text - https://rosettacode.org/wiki/Terminal_control/Coloured_text
// Transliterated from main_py.py (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// D65: raw ANSI codes. NO_COLOR (which verify sets) is ignored on purpose: the task is to write colour codes.
const esc = "\x1b[";
const reset = esc + "0m";

function line(codes: string, text: string): void {
  console.log(codes + text + reset);
}

line(esc + "31m", "FATAL ERROR! Cannot write to /boot/vmlinuz-3.2.0-33-generic");
line(esc + "44m" + esc + "33m", "What a cute console!");
line("", "This is an " + esc + "1m" + "important" + esc + "22m" + " word");
line(esc + "33m", "Rosetta Code!");
line(esc + "36m", "Rosetta Code!");
line(esc + "32m", "Rosetta Code!");
line(esc + "35m", "Rosetta Code!");
line(esc + "43m" + esc + "34m" + esc + "1m", " ".repeat(40) + " == Good Bye!");
