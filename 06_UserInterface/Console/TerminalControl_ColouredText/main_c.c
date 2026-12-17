// Rosetta Code: Terminal control/Coloured text - https://rosettacode.org/wiki/Terminal_control/Coloured_text
// Based on the Rosetta Code C solution (GFDL 1.3), adapted to the shared output (printf of \033[ sequences). See ATTRIBUTION.md.
// D65: raw ANSI codes, no curses. NO_COLOR (which verify sets) is ignored on purpose: the task is to write colour codes.
#include <stdio.h>

#define RESET "\033[0m"

int main(void)
{
	printf("\033[31m" "FATAL ERROR! Cannot write to /boot/vmlinuz-3.2.0-33-generic" RESET "\n");
	printf("\033[44m\033[33m" "What a cute console!" RESET "\n");
	printf("This is an \033[1mimportant\033[22m word" RESET "\n");
	printf("\033[33m" "Rosetta Code!" RESET "\n");
	printf("\033[36m" "Rosetta Code!" RESET "\n");
	printf("\033[32m" "Rosetta Code!" RESET "\n");
	printf("\033[35m" "Rosetta Code!" RESET "\n");
	printf("\033[43m\033[34m\033[1m%*s == Good Bye!" RESET "\n", 40, "");
	return 0;
}
