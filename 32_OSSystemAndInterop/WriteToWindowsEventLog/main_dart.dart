// Rosetta Code: Write to Windows event log - https://rosettacode.org/wiki/Write_to_Windows_event_log
// Transliterated from main_c.c (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import 'dart:ffi';
import 'dart:io';

typedef _RegisterC = Pointer<Void> Function(Pointer<Void>, Pointer<Void>);
typedef _RegisterD = Pointer<Void> Function(Pointer<Void>, Pointer<Void>);
typedef _ReportC = Int32 Function(Pointer<Void>, Uint16, Uint16, Uint32, Pointer<Void>, Uint16, Uint32,
    Pointer<Void>, Pointer<Void>);
typedef _ReportD = int Function(Pointer<Void>, int, int, int, Pointer<Void>, int, int, Pointer<Void>,
    Pointer<Void>);
typedef _DeregC = Int32 Function(Pointer<Void>);
typedef _DeregD = int Function(Pointer<Void>);
typedef _MallocC = Pointer<Void> Function(IntPtr);
typedef _MallocD = Pointer<Void> Function(int);

// Allocate a NUL-terminated UTF-16 copy of [s] with the C runtime's malloc.
Pointer<Void> _wide(_MallocD malloc, String s) {
  final units = s.codeUnits;
  final p = malloc((units.length + 1) * 2).cast<Uint16>();
  for (var i = 0; i < units.length; i++) {
    p[i] = units[i];
  }
  p[units.length] = 0;
  return p.cast<Void>();
}

void main() {
  const source = 'WriteToWindowsEventLog';
  const message = 'Rosetta Code example: write to the Windows event log';
  final adv = DynamicLibrary.open('advapi32.dll');
  final register = adv.lookupFunction<_RegisterC, _RegisterD>('RegisterEventSourceW');
  final report = adv.lookupFunction<_ReportC, _ReportD>('ReportEventW');
  final deregister = adv.lookupFunction<_DeregC, _DeregD>('DeregisterEventSource');
  final malloc = DynamicLibrary.open('msvcrt.dll').lookupFunction<_MallocC, _MallocD>('malloc');

  final src = _wide(malloc, source);
  final msg = _wide(malloc, message);
  final strings = malloc(8);
  strings.cast<Pointer<Void>>().value = msg;

  final h = register(nullptr, src);
  if (h == nullptr) {
    stderr.writeln('RegisterEventSource failed');
    exit(1);
  }
  // EVENTLOG_INFORMATION_TYPE = 4, category 0, id 1000, no SID, 1 string, no raw data
  final ok = report(h, 4, 0, 1000, nullptr, 1, 0, strings, nullptr);
  deregister(h);
  if (ok == 0) {
    stderr.writeln('ReportEvent failed');
    exit(1);
  }
  print('Wrote event 1000 (Information) from source $source to the Windows Application log');
}
