// Rosetta Code: Cartesian product of two or more lists - https://rosettacode.org/wiki/Cartesian_product_of_two_or_more_lists
// Based on the Rosetta Code C solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
#include <stdio.h>

/* Recursive product from the Rosetta Code solution; the sets are given directly instead of parsed from a string,
   and tuples print as [a, b] separated by ", ". */
static int printed = 0;

void cartesianProduct(int** sets, int* setLengths, int* currentSet, int numSets, int times){
	int i,j;

	if(times==numSets){
		if(printed++) printf(", ");
		printf("[");
		for(i=0;i<times;i++){
			if(i) printf(", ");
			printf("%d",currentSet[i]);
		}
		printf("]");
	}
	else{
		for(j=0;j<setLengths[times];j++){
			currentSet[times] = sets[times][j];
			cartesianProduct(sets,setLengths,currentSet,numSets,times+1);
		}
	}
}

void printSet(int* set, int len){
	int j;
	printf("[");
	for(j=0;j<len;j++){
		if(j) printf(", ");
		printf("%d",set[j]);
	}
	printf("]");
}

void run(int** sets, int* setLengths, int numSets){
	int i, currentSet[8];
	for(i=0;i<numSets;i++){
		if(i) printf(" x ");
		printSet(sets[i],setLengths[i]);
	}
	printf("\n[");
	printed = 0;
	cartesianProduct(sets,setLengths,currentSet,numSets,0);
	printf("]\n\n");
}

int main(void)
{
	int a1[] = {1,2}, a2[] = {3,4}, e[] = {0};
	int b1[] = {1776,1789}, b2[] = {7,12}, b3[] = {4,14,23}, b4[] = {0,1};
	int c1[] = {1,2,3}, c2[] = {30}, c3[] = {500,100};

	int* s1[] = {a1,a2};   int l1[] = {2,2};
	int* s2[] = {a2,a1};   int l2[] = {2,2};
	int* s3[] = {a1,e};    int l3[] = {2,0};
	int* s4[] = {e,a1};    int l4[] = {0,2};
	int* s5[] = {b1,b2,b3,b4}; int l5[] = {2,2,3,2};
	int* s6[] = {c1,c2,c3};    int l6[] = {3,1,2};
	int* s7[] = {c1,e,c3};     int l7[] = {3,0,2};

	run(s1,l1,2);
	run(s2,l2,2);
	run(s3,l3,2);
	run(s4,l4,2);
	run(s5,l5,4);
	run(s6,l6,3);
	run(s7,l7,3);
	return 0;
}
