// Rosetta Code: Sum digits of an integer - https://rosettacode.org/wiki/Sum_digits_of_an_integer
// Based on the Rosetta Code Dart solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Changed for the current toolchain: Dart 3 no longer allows `var` on a parameter (typed `num` instead).
import 'dart:math';

num sumDigits(num number, num nBase) {
  if (number < 0) number = -number; // convert negative numbers to positive
  if (nBase < 2) nBase = 2;         // nBase can't be less than 2
  num sum = 0;
  while (number > 0) {
    sum += number % nBase;
    number ~/= nBase;
  }
  return sum;
}

void main() {
  print(sumDigits(1, 10));
  print(sumDigits(12345, 10));
  print(sumDigits(-123045, 10));
  print(sumDigits(0xfe, 16));
  print(sumDigits(0xf0e, 16));
}
