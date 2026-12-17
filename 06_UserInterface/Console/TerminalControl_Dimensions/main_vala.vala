// Rosetta Code: Terminal control/Dimensions - https://rosettacode.org/wiki/Terminal_control/Dimensions
// Transliterated from main_c.c (Rosetta Code has no Vala solution; the ioctl TIOCGWINSZ code of the Rosetta Code C solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
[CCode (cname = "ioctl", cheader_filename = "sys/ioctl.h")]
extern int ioctl (int fd, ulong request, [CCode (array_length = false)] ushort[] ws);

[CCode (cname = "TIOCGWINSZ", cheader_filename = "sys/ioctl.h")]
extern const ulong TIOCGWINSZ;

void main () {
    int columns = 80; // fallback when stdout is not a console (D65)
    int rows = 25;
    ushort[] ws = new ushort[4]; // struct winsize: ws_row, ws_col, ws_xpixel, ws_ypixel
    if (ioctl (1, TIOCGWINSZ, ws) == 0) {
        rows = ws[0];
        columns = ws[1];
    }
    print ("(%d, %d)\n", columns, rows);
}
