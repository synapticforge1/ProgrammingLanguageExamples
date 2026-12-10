// Rosetta Code: Text processing/1 - https://rosettacode.org/wiki/Text_processing/1
// Transliterated from main_py.py (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import 'dart:io';

// toStringAsFixed rounds an exact tie (such as 1.0625) up; Python, C and the expected output round it to even.
String f3(double v) {
  final n = v * 2000;
  if (n == n.truncateToDouble() && n % 2 == 1 && n % 125 == 0 && n / 2000 == v) {
    var m = (n - 1) / 2;
    if (m % 2 == 1) m++;
    return (m / 1000).toStringAsFixed(3);
  }
  return v.toStringAsFixed(3);
}

void main() {
  final rx = RegExp(r'\s+');
  var grandTotal = 0.0;
  var readings = 0;
  var date = '';
  var run = 0;
  var maxRun = -1;
  var finishLine = '';

  for (final line in File('rsc/readings.txt').readAsLinesSync()) {
    if (line.trim().isEmpty) continue;
    final fields = line.trim().split(rx);
    date = fields[0];
    if (fields.length == 49) {
      var accept = 0;
      var total = 0.0;
      for (var i = 1; i < fields.length; i += 2) {
        if (int.parse(fields[i + 1]) >= 1) {
          accept++;
          total += double.parse(fields[i]);
          if (run > maxRun) {
            maxRun = run;
            finishLine = date;
          }
          run = 0;
        } else {
          run++;
        }
      }
      grandTotal += total;
      readings += accept;
      final avg = accept > 0 ? total / accept : 0.0;
      print('Line:  $date  Reject: ${(24 - accept).toString().padLeft(2)}  '
          'Accept: ${accept.toString().padLeft(2)}  '
          'Line_tot: ${f3(total).padLeft(7)}  '
          'Line_avg: ${f3(avg).padLeft(7)}');
    } else {
      print('Line:  $date does not have 49 fields and has been ignored');
    }
  }

  if (run > maxRun) {
    maxRun = run;
    finishLine = date;
  }

  final average = readings > 0 ? grandTotal / readings : 0.0;
  print('\nFile     = readings.txt');
  print('Total    = ${f3(grandTotal).padLeft(7)}');
  print('Readings = $readings');
  print('Average  = ${f3(average).padRight(7)}');
  print('\nMaximum run of $maxRun consecutive false readings');
  print('ends at line starting with date: $finishLine');
}
