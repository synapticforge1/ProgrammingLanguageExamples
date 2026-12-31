// Rosetta Code: Sum of squares - https://rosettacode.org/wiki/Sum_of_squares
// Based on the Rosetta Code Dart solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
sumOfSquares(list) {
  num sum=0;
  list.forEach((n) { sum+=(n*n); });
  return sum;
}

num sumOfSquares2(List<num> l) => l.map((num x)=>x*x)
				  .fold(0, (num p,num n)=> p + n);

main() {
  print(sumOfSquares([1,2,3,4,5]));
  print(sumOfSquares2([1,2,3,4,5]));
  print([1,2,3,4,5].fold<int>(0, (p, n) => p + n * n));
  print(sumOfSquares([]));
}
