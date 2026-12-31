// Rosetta Code: Sum of elements below main diagonal of matrix - https://rosettacode.org/wiki/Sum_of_elements_below_main_diagonal_of_matrix
// Based on the Rosetta Code C solution (GFDL 1.3), adapted to the shared test data (built in, not read from a file; prints only the sum). See ATTRIBUTION.md.
#include<stdlib.h>
#include<stdio.h>

typedef struct{
	int rows,cols;
	int** dataSet;
}matrix;

int findSum(matrix rosetta){
	int i,j,sum = 0;

	for(i=1;i<rosetta.rows;i++){
		for(j=0;j<i;j++){
			sum += rosetta.dataSet[i][j];
		}
	}

	return sum;
}

int main(void)
{
	static const int init[5][5] = {
		{1,3,7,8,10},
		{2,4,16,14,4},
		{3,1,9,18,11},
		{12,14,17,18,20},
		{7,1,3,9,5}
	};
	matrix data;
	int i,j;

	data.rows = 5;
	data.cols = 5;
	data.dataSet = (int**)malloc(data.rows*sizeof(int*));
	for(i=0;i<data.rows;i++){
		data.dataSet[i] = (int*)malloc(data.cols*sizeof(int));
		for(j=0;j<data.cols;j++)
			data.dataSet[i][j] = init[i][j];
	}

	printf("%d\n",findSum(data));

	return 0;
}
