// Rosetta Code: Mutual recursion - https://rosettacode.org/wiki/Mutual_recursion
// Based on the Rosetta Code Dart solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// The RC code names the functions the other way round (M(0) = 1); here F is the
// female sequence (F(0) = 1) and M the male one (M(0) = 0), as the task defines them.
int F(int n) => n==0?1:n-M(F(n-1));
int M(int n) => n==0?0:n-F(M(n-1));

main() {
  print([for (int i=0;i<20;i++) F(i)]);
  print([for (int i=0;i<20;i++) M(i)]);
}
