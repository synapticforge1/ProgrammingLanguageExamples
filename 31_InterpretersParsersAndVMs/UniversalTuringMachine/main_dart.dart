// Rosetta Code: Universal Turing machine - https://rosettacode.org/wiki/Universal_Turing_machine
// Transliterated from main_py.py (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
class Rule {
  final String state, read, write, dir, next;
  Rule(this.state, this.read, this.write, this.dir, this.next);
}

void runUtm(String halt, String state, String blank, List<String> tape, List<Rule> ruleList) {
  var pos = 0;
  if (tape.isEmpty) tape = [blank];
  final rules = <String, Rule>{};
  for (final r in ruleList) {
    rules['${r.state} ${r.read}'] = r;
  }
  var st = state;
  while (true) {
    final sb = StringBuffer('$st \t ');
    for (var i = 0; i < tape.length; i++) {
      sb.write(i == pos ? '[${tape[i]}] ' : '${tape[i]} ');
    }
    print(sb.toString());

    if (st == halt) break;
    final rule = rules['$st ${tape[pos]}'];
    if (rule == null) break;

    tape[pos] = rule.write;
    if (rule.dir == 'left') {
      if (pos > 0) {
        pos -= 1;
      } else {
        tape.insert(0, blank);
      }
    }
    if (rule.dir == 'right') {
      pos += 1;
      if (pos >= tape.length) tape.add(blank);
    }
    st = rule.next;
  }
}

List<Rule> parse(List<String> lines) => [
      for (final l in lines)
        () {
          final p = l.split(RegExp(r'\s+'));
          return Rule(p[0], p[1], p[2], p[3], p[4]);
        }()
    ];

void main() {
  print('incr machine\n');
  runUtm('qf', 'q0', 'B', '111'.split(''), parse(['q0 1 1 right q0', 'q0 B 1 stay  qf']));

  print('\nbusy beaver\n');
  runUtm('halt', 'a', '0', [], parse([
    'a 0 1 right b',
    'a 1 1 left  c',
    'b 0 1 left  a',
    'b 1 1 right b',
    'c 0 1 left  b',
    'c 1 1 stay  halt'
  ]));

  print('\nsorting test\n');
  runUtm('STOP', 'A', '0', '2 2 2 1 2 2 1 2 1 2 1 2 1 2'.split(' '), parse([
    'A 1 1 right A',
    'A 2 3 right B',
    'A 0 0 left  E',
    'B 1 1 right B',
    'B 2 2 right B',
    'B 0 0 left  C',
    'C 1 2 left  D',
    'C 2 2 left  C',
    'C 3 2 left  E',
    'D 1 1 left  D',
    'D 2 2 left  D',
    'D 3 1 right A',
    'E 1 1 left  E',
    'E 0 0 right STOP'
  ]));
}
