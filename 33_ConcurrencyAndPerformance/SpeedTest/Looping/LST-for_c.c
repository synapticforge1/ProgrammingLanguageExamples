#include <time.h>
#include <stdio.h>

int main(){
    clock_t start = clock();
    int i;
    for (i=1; i<=100000; i++) {
        printf("%d ", i);
    }
    printf("\n");
    clock_t stop = clock();
    double elapsed = (double)(stop - start) * 1000.0 / CLOCKS_PER_SEC;
    printf("Time elapsed in ms: %f", elapsed);
}
