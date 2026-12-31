// Rosetta Code: Statistics/Basic - https://rosettacode.org/wiki/Statistics/Basic
// Adapted from the Rosetta Code Dart solution (GFDL 1.3), updated for Dart 3 (typed lists, no List constructor); the naive method is added. See ATTRIBUTION.md.
// Shared data (D29): minstd numbers (state starts at 1, state = state * 48271 mod 2147483647, number = state / 2147483647), one sequence through all five sizes.
import 'dart:math' as Math show sqrt, pow, max;

int state = 1;

// Returns the next number of the shared generator
double nextDouble() {
  state = state * 48271 % 2147483647;
  return state / 2147483647;
}

// Returns average/mean of a list of numbers
double mean(List<double> l) => l.reduce((double value, double element) => value + element) / l.length;

// Returns standard deviation of a list of numbers, from the squared distances to the mean
double naiveStdev(List<double> l) {
  double m = mean(l);
  return Math.sqrt(l.map((double x) => (x - m) * (x - m)).reduce((double value, double element) => value + element) / l.length);
}

// Returns standard deviation of a list of numbers, from the sum of the squares
double stdev(List<double> l) => Math.sqrt((1 / l.length) * l.map((double x) => x * x).reduce((double value, double element) => value + element) - Math.pow(mean(l), 2));

/* CODE TO PRINT THE HISTOGRAM STARTS HERE
 *
 * 	Histogram has ten fields, one for every tenth between 0 and 1
 * 	To do this, we save the histogram as a global variable
 * 	that will hold the number of occurences of each tenth in the sample
 */
List<int> histogram = List.filled(10, 0);

/*
 * METHOD TO CREATE A RANDOM SAMPLE OF n NUMBERS (Returns a list)
 *
 * 	While creating each value, this method also increments the
 * 	appropriate index of the histogram
 */
List<double> randomsample(int n) {
  List<double> l = List.filled(n, 0.0);
  histogram = List.filled(10, 0);
  for (int i = 0; i < n; i++) {
    l[i] = nextDouble();
    histogram[conv(l[i])] += 1;
  }
  return l;
}

/*
 * METHOD TO RETURN A STRING OF n PLUS SIGNS (yay ASCII art)
 */
String stars(int n) {
  String s = '';
  for (int i = 0; i < n; i++) {
    s = s + '+';
  }
  return s;
}

/*
 * METHOD TO DRAW THE HISTOGRAM
 * 1) Get the largest of all the values in the histogram
 * 2) For every field in the histogram print plus signs,
 *    scaled so that the largest field gets 50
 */
void drawhistogram() {
  int most = histogram.reduce((int element, int value) => Math.max(element, value));
  for (int i = 0; i < 10; i++) {
    print('${i / 10}: ' + stars(histogram[i] * 50 ~/ most));
  }
}

/* HELPER METHOD:
 * 	converts values between 0-1 to integers between 0-9 inclusive
 * 	useful to figure out which random value generated
 *	corresponds to which field in the histogram
 */
int conv(double i) => (10 * i).floor();

/* MAIN FUNCTION
 *
 * Create 5 histograms and print the mean and standard deviation for each:
 * 	1) Sample Size = 10
 *	2) Sample Size = 100
 *	3) Sample Size = 1000
 *	4) Sample Size = 10000
 *	5) Sample Size = 100000
 */
void main() {
  List<int> sampleSizes = [10, 100, 1000, 10000, 100000];
  for (int samplesize in sampleSizes) {
    print('\n##\n## $samplesize numbers\n##');
    List<double> l = randomsample(samplesize);
    String m = mean(l).toStringAsFixed(6);
    print('  Naive  method: sd: ${naiveStdev(l).toStringAsFixed(6)}, mean: $m');
    print('  Second method: sd: ${stdev(l).toStringAsFixed(6)}, mean: $m');
    print('');
    drawhistogram();
    print('');
  }
}
