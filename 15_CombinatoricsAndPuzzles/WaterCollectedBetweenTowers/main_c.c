// Rosetta Code: Water collected between towers - https://rosettacode.org/wiki/Water_collected_between_towers
// Based on the Rosetta Code C solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Changed (D99): the last-but-one test is i < size-2 (was i != size-2): after a jump i can be size-1, and arr[i+1] was then read past the end.
#include <stdio.h>
#include <stdlib.h>

int getWater(int* arr,int start,int end,int cutoff){
	int i, sum = 0;

	for(i=start;i<=end;i++)
		sum += ((arr[cutoff] > arr[i])?(arr[cutoff] - arr[i]):0);

	return sum;
}

int netWater(int* arr,int size){
	int i, j, ref1, ref2, marker = 0, markerSet = 0,sum = 0;

	if(size<3)
		return 0;

	for(i=0;i<size-1;i++){
		start:if(i<size-2 && arr[i]>arr[i+1]){
				ref1 = i;

				for(j=ref1+1;j<size;j++){
					if(arr[j]>=arr[ref1]){
						ref2 = j;

						sum += getWater(arr,ref1+1,ref2-1,ref1);

						i = ref2;

						goto start;
					}

					else if(j!=size-1 && arr[j] < arr[j+1] && (markerSet==0||(arr[j+1]>=arr[marker]))){
						marker = j+1;
						markerSet = 1;
					}
				}

				if(markerSet==1){
					sum += getWater(arr,ref1+1,marker-1,marker);

					i = marker;

					markerSet = 0;

					goto start;
				}
			}
		}

	return sum;
}

static void print_list(const char* label, const int* a, int n){
	printf("%s[", label);
	for(int i=0;i<n;i++)
		printf(i ? ", %d" : "%d", a[i]);
	printf("]\n");
}

static int max_of(int a, int b){ return a > b ? a : b; }
static int min_of(int a, int b){ return a < b ? a : b; }

static void show(int* tower, int n){
	int highest_left[16], highest_right[16], water_level[16];
	for(int i=0;i<n;i++){
		highest_left[i] = 0;
		highest_right[i] = 0;
		for(int k=0;k<i;k++) highest_left[i] = max_of(highest_left[i], tower[k]);
		for(int k=i+1;k<n;k++) highest_right[i] = max_of(highest_right[i], tower[k]);
		water_level[i] = max_of(min_of(highest_left[i], highest_right[i]) - tower[i], 0);
	}
	print_list("highest_left:   ", highest_left, n);
	print_list("highest_right:  ", highest_right, n);
	print_list("water_level:    ", water_level, n);
	print_list("tower_level:    ", tower, n);
	printf("total_water:    %d\n\n", netWater(tower, n));
}

int main(void)
{
	int t1[] = {1, 5, 3, 7, 2};
	int t2[] = {5, 3, 7, 2, 6, 4, 5, 9, 1, 2};
	int t3[] = {2, 6, 3, 5, 2, 8, 1, 4, 2, 2, 5, 3, 5, 7, 4, 1};
	int t4[] = {5, 5, 5, 5};
	int t5[] = {5, 6, 7, 8};
	int t6[] = {8, 7, 7, 6};
	int t7[] = {6, 7, 10, 7, 6};
	show(t1, 5);
	show(t2, 10);
	show(t3, 16);
	show(t4, 4);
	show(t5, 4);
	show(t6, 4);
	show(t7, 5);
	return 0;
}
