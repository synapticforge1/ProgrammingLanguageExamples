// Rosetta Code: Ackermann function - https://rosettacode.org/wiki/Ackermann_function
// Based on the Rosetta Code Dart solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
int A(int m, int n) => m==0 ? n+1 : n==0 ? A(m-1,1) : A(m-1,A(m,n-1));

main() {
  for (var m = 0; m <= 4; m++) {
    for (var n = 0; n < 5 - m; n++) {
      print('A($m, $n) = ${A(m, n)}');
    }
  }
}
