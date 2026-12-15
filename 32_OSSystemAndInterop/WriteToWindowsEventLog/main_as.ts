// Rosetta Code: Write to Windows event log - https://rosettacode.org/wiki/Write_to_Windows_event_log
// Transliterated from main_ts.ts (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Exempt (D39): WASI has no Win32 API or child processes, so nothing can be written to the Windows event log.
// This version builds the event record the other languages write and prints it instead (it is not written anywhere).
class EventRecord {
  constructor(
    public log: string,
    public source: string,
    public type: string,
    public id: i32,
    public message: string
  ) {}
}

const record = new EventRecord(
  "Application",
  "WriteToWindowsEventLog",
  "Information",
  1000,
  "Rosetta Code example: write to the Windows event log"
);
console.log(
  "Event record, not written (no Win32 under WASI): log=" + record.log +
  " source=" + record.source + " type=" + record.type + " id=" + record.id.toString() +
  " message=\"" + record.message + "\""
);
