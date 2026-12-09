static int ack(int m, int n) {
    if (m == 0) {return n + 1;}
    else if (n == 0) {return ack(m - 1, 1);}
    else {return ack(m - 1, ack(m, n - 1));}}
static void main() {
    for (int m=0;m<=4;m++ ) {
        for (int n=0;n<5-m;n++) {
            System.out.printf("A(%d, %d) = %d\n",m,n,ack(m, n));}}}