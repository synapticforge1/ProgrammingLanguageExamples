// Rosetta Code: Sorting algorithms/Patience sort - https://rosettacode.org/wiki/Sorting_algorithms/Patience_sort
// Adapted from the Rosetta Code C solution (GFDL 1.3), rewritten for fixed test data, with the invalid free() of the variable-length array removed. See ATTRIBUTION.md.
#include<stdlib.h>
#include<stdio.h>

int* patienceSort(int* arr,int size){
	int decks[size][size],i,j,min,pickedRow;

	int *count = (int*)calloc(sizeof(int),size),*sortedArr = (int*)malloc(size*sizeof(int));

	for(i=0;i<size;i++){
		for(j=0;j<size;j++){
			if(count[j]==0 || (count[j]>0 && decks[j][count[j]-1]>=arr[i])){
				decks[j][count[j]] = arr[i];
				count[j]++;
				break;
			}
		}
	}

	min = decks[0][count[0]-1];
	pickedRow = 0;

	for(i=0;i<size;i++){
		for(j=0;j<size;j++){
			if(count[j]>0 && decks[j][count[j]-1]<min){
				min = decks[j][count[j]-1];
				pickedRow = j;
			}
		}
		sortedArr[i] = min;
		count[pickedRow]--;

		for(j=0;j<size;j++)
			if(count[j]>0){
				min = decks[j][count[j]-1];
				pickedRow = j;
				break;
			}
	}

	free(count);

	return sortedArr;
}

static void printArray(const int *a, int n){
	for(int i=0;i<n;i++)
		printf("%d%s", a[i], i==n-1 ? "\n" : " ");
}

int main(void)
{
	int arr[] = {4, 65, 2, -31, 0, 99, 2, 83, 782, 1};
	int n = sizeof arr / sizeof arr[0];
	int *sortedArr;

	printArray(arr, n);
	sortedArr = patienceSort(arr, n);
	printArray(sortedArr, n);
	free(sortedArr);

	return 0;
}
