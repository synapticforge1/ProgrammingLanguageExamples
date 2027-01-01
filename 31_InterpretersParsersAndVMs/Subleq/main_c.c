// Rosetta Code: Subleq - https://rosettacode.org/wiki/Subleq
// Based on the Rosetta Code C solution (GFDL 1.3) saved earlier in this collection (Subleq_c.c), adapted to the shared test data (rsc/subleqCode.txt). See ATTRIBUTION.md.
// Changed (D99): the program knows the size of its memory: an address outside it, a missing file and a wrong count end with a message.
#include <stdlib.h>
#include <stdio.h>

static void
fail(const char *message)
{
	fflush(stdout);
	fprintf(stderr, "%s\n", message);
	exit(1);
}

/* The memory cell at an address, if there is one. */
static int *
cell(int *code, int size, int address)
{
	if(address < 0 || address >= size)
		fail("address outside the program");
	return &code[address];
}

void
subleq(int *code, int size)
{
	int ip = 0, a, b, c, nextIP;
	char ch;
	while(0 <= ip) {
		if(ip > size - 3)
			fail("the program runs past its end");
		nextIP = ip + 3;
		a = code[ip];
		b = code[ip + 1];
		c = code[ip + 2];
		if(a == -1) {
			*cell(code, size, b) = scanf("%c", &ch) == 1 ? (int)ch : -1;
		} else if(b == -1) {
			printf("%c", (char)*cell(code, size, a));
		} else {
			int *target = cell(code, size, b);
			*target = (int)((unsigned)*target - (unsigned)*cell(code, size, a));
			if(*target <= 0)
				nextIP = c;
		}
		ip = nextIP;
	}
}

void
processFile(char *fileName)
{
	int *dataSet, i, num;
	FILE *fp = fopen(fileName, "r");
	if(fp == NULL)
		fail("cannot open the program file");
	if(fscanf(fp, "%d", &num) != 1 || num < 3 || num > 1000000)
		fail("the first number must be the count of numbers, 3 to 1000000");
	dataSet = (int *)malloc(num * sizeof(int));
	if(dataSet == NULL)
		fail("out of memory");
	for(i = 0; i < num; i++)
		if(fscanf(fp, "%d", &dataSet[i]) != 1)
			fail("the program file is shorter than its count");
	fclose(fp);
	subleq(dataSet, num);
	free(dataSet);
}

int
main()
{
	processFile("rsc/subleqCode.txt");
	return 0;
}
