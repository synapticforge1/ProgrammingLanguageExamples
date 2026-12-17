// Rosetta Code: Terminal control/Coloured text - https://rosettacode.org/wiki/Terminal_control/Coloured_text
// Transliterated from main_py.py (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// D65: raw ANSI codes. NO_COLOR (which verify sets) is ignored on purpose: the task is to write colour codes.
import std::io;

const String ESC = "\e[";
const String RESET = "\e[0m";

fn void line(String codes, String text)
{
	io::printfn("%s%s%s", codes, text, RESET);
}

fn void main()
{
	line("\e[31m", "FATAL ERROR! Cannot write to /boot/vmlinuz-3.2.0-33-generic");
	line("\e[44m\e[33m", "What a cute console!");
	line("", "This is an \e[1mimportant\e[22m word");
	line("\e[33m", "Rosetta Code!");
	line("\e[36m", "Rosetta Code!");
	line("\e[32m", "Rosetta Code!");
	line("\e[35m", "Rosetta Code!");
	line("\e[43m\e[34m\e[1m", "                                         == Good Bye!");
}
