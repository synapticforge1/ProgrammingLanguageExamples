int ack(int m, int n) {
  if (m == 0) return n + 1;
  if (n == 0) return ack(m - 1, 1);
  return ack(m - 1, ack(m, n - 1));}
void main() {
  for (int m = 0; m <= 4; m++) {
    for (int n = 0; n < 5 - m; n++) {
      print('A($m, $n) = ${ack(m, n)}');}}}