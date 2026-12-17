// Rosetta Code: Terminal control/Display an extended character - https://rosettacode.org/wiki/Terminal_control/Display_an_extended_character
// Based on the Rosetta Code C solution (GFDL 1.3), adapted to print the pound sign as UTF-8 bytes. See ATTRIBUTION.md. The RC code printed it twice; once is enough.
#include <stdio.h>

int
main()
{
	puts("\302\243"); /* if your terminal is utf-8 */
	return 0;
}
