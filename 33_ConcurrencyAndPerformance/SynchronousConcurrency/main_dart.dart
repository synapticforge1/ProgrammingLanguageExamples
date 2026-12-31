// Rosetta Code: Synchronous concurrency - https://rosettacode.org/wiki/Synchronous_concurrency
// Written for this collection from the task description (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import 'dart:async';
import 'dart:io';
import 'dart:isolate';

// The printer runs in its own isolate: it prints each line it receives and,
// when the reader sends null, sends back the number of lines printed.
void printer(SendPort toReader) {
  final inbox = ReceivePort();
  toReader.send(inbox.sendPort);
  var count = 0;
  inbox.listen((message) {
    if (message == null) {
      toReader.send(count);
      inbox.close();
    } else {
      print(message);
      count++;
    }
  });
}

Future<void> main() async {
  final fromPrinter = ReceivePort();
  await Isolate.spawn(printer, fromPrinter.sendPort);
  final replies = StreamIterator(fromPrinter);
  await replies.moveNext();
  final toPrinter = replies.current as SendPort;

  for (final line in File('rsc/input.txt').readAsLinesSync()) {
    toPrinter.send(line);
  }
  toPrinter.send(null);

  await replies.moveNext();
  print('Printed ${replies.current} lines.');
  await replies.cancel();
}
