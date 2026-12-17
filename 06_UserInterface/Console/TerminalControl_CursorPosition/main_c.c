// Rosetta Code: Terminal control/Cursor positioning - https://rosettacode.org/wiki/Terminal_control/Cursor_positioning
// Based on the Rosetta Code C solution (GFDL 1.3). See ATTRIBUTION.md.
#include <stdio.h>
int main()
{
	printf("\033[6;3HHello\n");
	return 0;
}
