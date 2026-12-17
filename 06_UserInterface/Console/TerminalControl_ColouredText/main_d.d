// Rosetta Code: Terminal control/Coloured text - https://rosettacode.org/wiki/Terminal_control/Coloured_text
// Based on the Rosetta Code D solution (GFDL 1.3), adapted to the shared output (its color enum and color() helper). See ATTRIBUTION.md.
// D65: raw ANSI codes. NO_COLOR (which verify sets) is ignored on purpose: the task is to write colour codes.
import std.conv,
       std.stdio;

enum Color {
    fgRed = 31,
    fgGreen,
    fgYellow,
    fgBlue,
    fgMagenta,
    fgCyan,

    bgYellow = 43,
    bgBlue,

    bold = 1,
    notBold = 22
}

string code(Color c) {
    return "\033[" ~ (cast(int) c).to!string ~ "m";
}

string color(string text, Color[] inks...) {
    string s;
    foreach (c; inks) s ~= c.code;
    return s ~ text ~ "\033[0m";
}

void main() {
    writeln("FATAL ERROR! Cannot write to /boot/vmlinuz-3.2.0-33-generic".color(Color.fgRed));
    writeln("What a cute console!".color(Color.bgBlue, Color.fgYellow));
    writeln(("This is an " ~ Color.bold.code ~ "important" ~ Color.notBold.code ~ " word").color());
    writeln("Rosetta Code!".color(Color.fgYellow));
    writeln("Rosetta Code!".color(Color.fgCyan));
    writeln("Rosetta Code!".color(Color.fgGreen));
    writeln("Rosetta Code!".color(Color.fgMagenta));
    writeln((replicate40() ~ " == Good Bye!").color(Color.bgYellow, Color.fgBlue, Color.bold));
}

string replicate40() {
    string s;
    foreach (i; 0 .. 40) s ~= ' ';
    return s;
}
