// Rosetta Code: Write to Windows event log - https://rosettacode.org/wiki/Write_to_Windows_event_log
// Transliterated from main_c.c (Rosetta Code has no JavaScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import { dlopen, FFIType, ptr } from "bun:ffi";

const SOURCE = "WriteToWindowsEventLog";
const MESSAGE = "Rosetta Code example: write to the Windows event log";

// NUL-terminated UTF-16LE copy of a string.
function wide(s) {
  const a = new Uint16Array(s.length + 1);
  for (let i = 0; i < s.length; i++) a[i] = s.charCodeAt(i);
  return a;
}

const { symbols } = dlopen("advapi32.dll", {
  RegisterEventSourceW: { args: [FFIType.ptr, FFIType.ptr], returns: FFIType.ptr },
  ReportEventW: {
    args: [FFIType.ptr, FFIType.u16, FFIType.u16, FFIType.u32, FFIType.ptr, FFIType.u16, FFIType.u32, FFIType.ptr, FFIType.ptr],
    returns: FFIType.i32,
  },
  DeregisterEventSource: { args: [FFIType.ptr], returns: FFIType.i32 },
});

const src = wide(SOURCE);
const msg = wide(MESSAGE);
const strings = new BigUint64Array([BigInt(ptr(msg))]);

const h = symbols.RegisterEventSourceW(null, ptr(src));
if (!h) {
  console.error("RegisterEventSource failed");
  process.exit(1);
}
// EVENTLOG_INFORMATION_TYPE = 4, category 0, id 1000, no SID, 1 string, no raw data
const ok = symbols.ReportEventW(h, 4, 0, 1000, null, 1, 0, ptr(strings), null);
symbols.DeregisterEventSource(h);
if (ok === 0) {
  console.error("ReportEvent failed");
  process.exit(1);
}
console.log(`Wrote event 1000 (Information) from source ${SOURCE} to the Windows Application log`);
