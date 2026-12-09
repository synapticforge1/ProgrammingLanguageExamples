import 'dart:collection';

const int STX = 2, ETX = 3;

int compareStrings(String a, String b) {
  return a.compareTo(b);
}

int bwt(String s, List<int> r) {
  int len = s.length + 2;
  List<String> table = [];
  if (s.contains(String.fromCharCode(STX)) ||
      s.contains(String.fromCharCode(ETX))) return 1;
  String ss = String.fromCharCode(STX) + s + String.fromCharCode(ETX);
  for (int i = 0; i < len; ++i) {
    String str = ss.substring(i) + ss.substring(0, i);
    table.add(str);
  }
  table.sort(compareStrings);
  for (int i = 0; i < len; ++i) {
    r[i] = table[i].codeUnitAt(len - 1);
  }
  return 0;
}

void ibwt(List<int> r, StringBuffer s) {
  int len = r.length;
  List<StringBuffer> table =
      List.generate(len, (_) => StringBuffer(), growable: false);
  for (int i = 0; i < len; ++i) {
    for (int j = 0; j < len; ++j) {
      table[j].write(String.fromCharCode(r[j]));
      table[j] = StringBuffer(table[j].toString().split('').reversed.join());
    }
    table.sort((a, b) => compareStrings(a.toString(), b.toString()));
  }
  for (int i = 0; i < len; ++i) {
    if (table[i].toString().endsWith(String.fromCharCode(ETX))) {
      s.write(table[i].toString().substring(1, len - 1));
      break;
    }
  }
}

String makePrintable(String s) {
  return s
      .replaceAll(String.fromCharCode(STX), '^')
      .replaceAll(String.fromCharCode(ETX), '|');
}

void main() {
  List<String> tests = [
    "banana",
    "appellee",
    "dogwood",
    "TO BE OR NOT TO BE OR WANT TO BE OR NOT?",
    "SIX.MIXED.PIXIES.SIFT.SIXTY.PIXIE.DUST.BOXES",
    "\u0002ABC\u0003"
  ];
  for (String test in tests) {
    String t = makePrintable(test);
    print(t);
    print(" --> ");
    List<int> r = List.filled(test.length + 2, 0);
    int res = bwt(test, r);
    if (res == 1) {
      print("ERROR: String can't contain STX or ETX");
    } else {
      t = makePrintable(String.fromCharCodes(r));
      print(t);
    }
    StringBuffer s = StringBuffer();
    ibwt(r, s);
    t = makePrintable(s.toString());
    print(" --> $t\n");
  }
}
