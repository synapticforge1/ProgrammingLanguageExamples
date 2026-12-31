// Rosetta Code: Vector - https://rosettacode.org/wiki/Vector
// Based on the Rosetta Code C solution (GFDL 1.3) saved earlier in this collection (Vector_c.c), adapted to the shared test data and output format (the output of main_py.py: slope and length, each rounded to 14 significant digits with %.14g, D74). See ATTRIBUTION.md.
#include <stdio.h>
#include <string.h>
#include <math.h>

typedef struct{
	double x,y;
}vector;

// the vector of the given slope and length, as main_py.py builds it
vector initVector(double slope,double length){
	vector c;
	double angle = atan(slope);

	c.x = length*sin(angle);
	c.y = length*cos(angle);

	return c;
}

vector addVector(vector a,vector b){
	vector c;

	c.x = a.x + b.x;
	c.y = a.y + b.y;

	return c;
}

vector subtractVector(vector a,vector b){
	vector c;

	c.x = a.x - b.x;
	c.y = a.y - b.y;

	return c;
}

vector multiplyVector(vector a,double b){
	vector c;

	c.x = b*a.x;
	c.y = b*a.y;

	return c;
}

vector divideVector(vector a,double b){
	vector c;

	c.x = a.x/b;
	c.y = a.y/b;

	return c;
}

// %.14g, plus ".0" on a whole number (Python's repr)
static void fmt(double x,char *buf){
	sprintf(buf,"%.14g",x);
	if(!strchr(buf,'.') && !strchr(buf,'e'))
		strcat(buf,".0");
}

void printVector(vector a){
	char s[64],l[64];

	fmt(a.y/a.x,s);
	fmt(sqrt(a.x*a.x + a.y*a.y),l);
	printf("Vector(slope=%s, length=%s)\n",s,l);
}

int main()
{
	vector v1 = initVector(1,1),v2;

	printf("Pretty print:\n");
	printVector(v1);

	printf("\nAddition:\n");
	v2 = addVector(v1,v1);
	printVector(v2);

	printf("\nSubtraction:\n");
	printVector(subtractVector(v2,v1));

	printf("\nMultiplication:\n");
	printVector(multiplyVector(v1,2));

	printf("\nDivision:\n");
	printVector(divideVector(v2,2));

	return 0;
}
