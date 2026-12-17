// Rosetta Code: Write language name in 3D ASCII - https://rosettacode.org/wiki/Write_language_name_in_3D_ASCII
// Adapted from the Rosetta Code C solution (GFDL 1.3), printing the shared Rosetta art instead of its own language name (D66: the shared art). See ATTRIBUTION.md.
#include <stdio.h>
const char *s = " ____                                      __         __\n/\\  _`\\                                   /\\ \\__     /\\ \\__\n\\ \\ \\L\\ \\      ___      ____     __       \\ \\ ,_\\    \\ \\ ,_\\      __\n \\ \\ ,  /     / __`\\   /',__\\   /'__`\\     \\ \\ \\/     \\ \\ \\/    /'__`\\\n  \\ \\ \\\\ \\   /\\ \\L\\ \\ /\\__, `\\ /\\  __/      \\ \\ \\_     \\ \\ \\_  /\\ \\L\\.\\_\n   \\ \\_\\ \\_\\ \\ \\____/ \\/\\____/ \\ \\____\\      \\ \\__\\     \\ \\__\\ \\ \\__/.\\_\\\n    \\/_/\\/ /  \\/___/   \\/___/   \\/____/       \\/__/      \\/__/  \\/__/\\/_/";
int main(void) { puts(s); return 0; }
