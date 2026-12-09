import 'dart:math';

isnarcissist(x) {
  num b = 0;
  var xs = x.toString().split('');
  num l = xs.length;
  for (int incr = 0; incr < l; incr++) {
    num p = int.parse(xs[incr]);
    b += pow(p,l);
  }
  if (x == b) {
    return true;
  } else {
    return false;
  }
}

main() {
  num n = 28;
  num cnt = 1;
  num i = 0;
  print("Finding the first ${n} Narcissistic numbers:");
  while (cnt <= n) {
    if (isnarcissist(i) == true) {
      print("${cnt}, ${i}");
      cnt++;
    }
    i++;
  }
}