// Rosetta Code: Thue-Morse - https://rosettacode.org/wiki/Thue-Morse
// Based on the Rosetta Code C solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Changed from the RC program: prints the sequence at every step (7 lines) instead of only the last one.
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

int main(int argc, char *argv[]){
	char sequence[256+1] = "0";
	char inverse[256+1] = "1";
	char buffer[256+1];
	int i;
	
	for(i = 0; i < 7; i++){
		puts(sequence);
		strcpy(buffer, sequence);
		strcat(sequence, inverse);
		strcat(inverse, buffer);
	}
	
	return 0;
}
