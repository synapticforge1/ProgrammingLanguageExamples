// Rosetta Code: Stack - https://rosettacode.org/wiki/Stack
// Transliterated from main_go.go (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
class Stack<T> {
  final List<T> _items = [];

  void push(T s) => _items.add(s);
  T pop() => _items.removeLast();
  T peek() => _items.last;
  bool get empty => _items.isEmpty;
}

void main() {
  final s = Stack<int>();
  print('empty: ${s.empty}');
  for (var i = 1; i <= 3; i++) {
    s.push(i);
    print('push $i');
  }
  print('empty: ${s.empty}');
  while (!s.empty) {
    print('pop ${s.pop()}');
  }
  print('empty: ${s.empty}');
}
