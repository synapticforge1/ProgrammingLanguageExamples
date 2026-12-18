// Rosetta Code: Simple database - https://rosettacode.org/wiki/Simple_database
// Transliterated from main_py.py (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Works on a copy of rsc/simdb.csv in work_dart/ (D82, removed at the end; removal retries because Windows can briefly hold a deleted file). -h help text and Python's repr quoting rules are not reproduced.
import 'dart:convert';
import 'dart:io';

const work = 'work_dart';
const dbPath = 'work_dart/simdb.csv';
final db = File(dbPath);

class Args {
  String command = 'pa', desc = '', tag = '', date = '';
  List<List<String>> fields = [];
  bool interactive = false;
}

// ---- CSV (quotes, doubled quotes, commas) ----
List<List<String>> parseCsv(String s) {
  final rows = <List<String>>[];
  var row = <String>[];
  final f = StringBuffer();
  var inq = false, any = false;
  for (var i = 0; i < s.length; i++) {
    final c = s[i];
    if (inq) {
      if (c == '"') {
        if (i + 1 < s.length && s[i + 1] == '"') {
          f.write('"');
          i++;
        } else {
          inq = false;
        }
      } else {
        f.write(c);
      }
    } else if (c == '"') {
      inq = true;
      any = true;
    } else if (c == ',') {
      row.add(f.toString());
      f.clear();
      any = true;
    } else if (c == '\n' || c == '\r') {
      if (c == '\r' && i + 1 < s.length && s[i + 1] == '\n') i++;
      if (any || f.isNotEmpty) {
        row.add(f.toString());
        rows.add(row);
      }
      row = <String>[];
      f.clear();
      any = false;
    } else {
      f.write(c);
      any = true;
    }
  }
  if (any || f.isNotEmpty) {
    row.add(f.toString());
    rows.add(row);
  }
  return rows;
}

String csvLine(List<String> row) =>
    row.map((f) => RegExp('[,"\r\n]').hasMatch(f) ? '"${f.replaceAll('"', '""')}"' : f).join(',') + '\n';

List<List<String>> readRows() => parseCsv(db.readAsStringSync());
String fld(List<String> r, int i) => i < r.length ? r[i] : '';

void printRecord(List<String> r) {
  stdout.write('\nDate: ${fld(r, 3)}\nTag: ${fld(r, 1)}\nDesc: ${fld(r, 0)}\nFields: ${fld(r, 2)}\n');
}

// ---- commands ----
void doAdd(Args a) {
  // a Python dict: a repeated key keeps its first place and takes the last value
  final d = <String, String>{}; // a Dart map keeps insertion order too
  for (final kv in a.fields) {
    d[kv[0]] = kv[1];
  }
  final fields = '{${d.entries.map((e) => "'${e.key}': '${e.value}'").join(', ')}}';
  db.writeAsStringSync(csvLine([a.desc, a.tag, fields, a.date]), mode: FileMode.append);
  stdout.write('Added record to simdb.csv\n');
}

void doRemove(Args a) {
  if (a.desc.isEmpty) {
    stdout.write('Error: -d (description) is required to identify the record to remove.\n');
    return;
  }
  if (!db.existsSync()) {
    stdout.write('Database not found.\n');
    return;
  }
  db.writeAsStringSync(readRows().where((r) => r[0] != a.desc).map(csvLine).join());
  stdout.write('Removed records matching "${a.desc}"\n');
}

void doPl() {
  if (!db.existsSync()) {
    stdout.write('Database empty or not found.\n');
    return;
  }
  final rows = readRows();
  if (rows.isNotEmpty) {
    printRecord(rows.last);
  } else {
    stdout.write('No records found.\n');
  }
}

void doPt(Args a) {
  if (a.tag.isEmpty) {
    stdout.write('Error: -t (tag) is required for this command.\n');
    return;
  }
  if (!db.existsSync()) {
    stdout.write('Database not found.\n');
    return;
  }
  for (final r in readRows()) {
    if (r.length > 1 && r[1] == a.tag) printRecord(r);
  }
}

void doPa() {
  if (!db.existsSync()) {
    stdout.write('Database not found.\n');
    return;
  }
  final recs = readRows().where((r) => r.length >= 4).toList();
  if (recs.isEmpty) {
    stdout.write('No records to display.\n');
    return;
  }
  // insertion sort: stable (List.sort is not)
  for (var i = 1; i < recs.length; i++) {
    final key = recs[i];
    var j = i - 1;
    while (j >= 0 && recs[j][3].compareTo(key[3]) > 0) {
      recs[j + 1] = recs[j];
      j--;
    }
    recs[j + 1] = key;
  }
  recs.forEach(printRecord);
}

String two(int n) => n.toString().padLeft(2, '0');

// returns false when the session should end
bool runLogic(Args a) {
  switch (a.command) {
    case 'exit':
      stdout.write('Exiting...\n');
      return false;
    case 'add':
      if (a.date.isEmpty) {
        final n = DateTime.now().toUtc();
        a.date = '${n.year.toString().padLeft(4, '0')}-${two(n.month)}-${two(n.day)}T${two(n.hour)}:${two(n.minute)}:${two(n.second)}.${(n.millisecond * 1000 + n.microsecond).toString().padLeft(6, '0')}+00:00';
      }
      doAdd(a);
    case 'remove':
      doRemove(a);
    case 'pl':
      doPl();
    case 'pt':
      doPt(a);
    case 'pa':
      doPa();
  }
  return true;
}

Args? parseArgs(List<String> t) {
  final a = Args();
  var have = false;
  for (var i = 0; i < t.length; i++) {
    final s = t[i];
    switch (s) {
      case '-d' || '--description':
        if (i + 1 >= t.length) return null;
        a.desc = t[++i];
      case '-t' || '--tag':
        if (i + 1 >= t.length) return null;
        a.tag = t[++i];
      case '-D' || '--date':
        if (i + 1 >= t.length) return null;
        a.date = t[++i];
      case '-f' || '--field':
        if (i + 2 >= t.length) return null;
        a.fields.add([t[i + 1], t[i + 2]]);
        i += 2;
      case '-i' || '--interactive':
        a.interactive = true;
      case 'add' || 'remove' || 'pl' || 'pt' || 'pa' || 'exit':
        if (have) return null;
        a.command = s;
        have = true;
      default:
        return null;
    }
  }
  return a;
}

// shlex.split: whitespace, 'single' and "double" quotes
List<String> shlex(String s) {
  final res = <String>[];
  final cur = StringBuffer();
  var inTok = false;
  String? q;
  for (final c in s.split('')) {
    if (q != null) {
      if (c == q) {
        q = null;
      } else {
        cur.write(c);
      }
    } else if (c == "'" || c == '"') {
      q = c;
      inTok = true;
    } else if (c == ' ' || c == '\t') {
      if (inTok) {
        res.add(cur.toString());
        cur.clear();
        inTok = false;
      }
    } else {
      cur.write(c);
      inTok = true;
    }
  }
  if (inTok) res.add(cur.toString());
  return res;
}

void startInteractive() {
  stdout.write("--- SimDB Interactive Mode (Type 'exit' to quit) ---\n");
  while (true) {
    stdout.write('\nsimdb> ');
    final l = stdin.readLineSync(encoding: utf8);
    if (l == null) break;
    final line = l.trim();
    if (line.isEmpty) continue;
    final a = parseArgs(shlex(line));
    if (a == null) {
      stderr.writeln('simdb: invalid arguments');
      continue;
    }
    if (!runLogic(a)) break;
  }
}

void removeWork() {
  final dir = Directory(work);
  for (var i = 0; i < 50; i++) {
    try {
      if (dir.existsSync()) dir.deleteSync(recursive: true);
    } catch (e) {
      // still held: retry
    }
    var there = true;
    try {
      there = dir.existsSync();
    } catch (e) {
      there = true;
    }
    if (!there) return;
    sleep(const Duration(milliseconds: 20));
  }
  dir.deleteSync(recursive: true);
}

void main(List<String> args) {
  removeWork();
  Directory(work).createSync(recursive: true);
  File('rsc/simdb.csv').copySync(dbPath);
  final a = parseArgs(args);
  if (a != null) {
    if (a.interactive) {
      startInteractive();
    } else {
      runLogic(a);
    }
  }
  removeWork();
}
