#include <stdio.h>

double mom(double w,double l) {
    return w * l * l / 8.0;
}

int main(){
    printf("%f", mom(100.0, 10.0)); return 0;
}