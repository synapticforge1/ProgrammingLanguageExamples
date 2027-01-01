// Rosetta Code: Write to Windows event log - https://rosettacode.org/wiki/Write_to_Windows_event_log
// Transliterated from main_c.c (Rosetta Code has no TypeScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import { dlopen, ptr } from "bun:ffi";
import process from "node:process";

const SOURCE = "WriteToWindowsEventLog";
const MESSAGE = "Rosetta Code example: write to the Windows event log";

// NUL-terminated UTF-16LE copy of a string.
function wide(s: string): Uint16Array<ArrayBuffer> {
  const a = new Uint16Array(s.length + 1);
  for (let i = 0; i < s.length; i++) a[i] = s.charCodeAt(i);
  return a;
}

const adv = dlopen("advapi32.dll", {
  RegisterEventSourceW: { args: ["ptr", "ptr"], returns: "ptr" },
  ReportEventW: {
    args: ["ptr", "u16", "u16", "u32", "ptr", "u16", "u32", "ptr", "ptr"],
    returns: "i32",
  },
  DeregisterEventSource: { args: ["ptr"], returns: "i32" },
});

const src = wide(SOURCE);
const msg = wide(MESSAGE);
const strings = new BigUint64Array([BigInt(ptr(msg))]);

const h = adv.symbols.RegisterEventSourceW(null, src);
if (h === null) {
  console.error("RegisterEventSource failed");
  process.exit(1);
}
// EVENTLOG_INFORMATION_TYPE = 4, category 0, id 1000, no SID, 1 string, no raw data
const ok = adv.symbols.ReportEventW(h, 4, 0, 1000, null, 1, 0, strings, null);
adv.symbols.DeregisterEventSource(h);
if (ok === 0) {
  console.error("ReportEvent failed");
  process.exit(1);
}
console.log(`Wrote event 1000 (Information) from source ${SOURCE} to the Windows Application log`);
