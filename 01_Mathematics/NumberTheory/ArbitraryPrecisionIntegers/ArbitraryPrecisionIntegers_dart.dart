import 'dart:math';

void main() {
  BigInt y = BigInt.from(pow(5, pow(4, pow(3, 2))));
  String yStr = y.toString();
  print(
      '5**4**3**2 = ${yStr.substring(0, 20)}...${yStr.substring(yStr.length - 20)} and has ${yStr.length} digits');
}
