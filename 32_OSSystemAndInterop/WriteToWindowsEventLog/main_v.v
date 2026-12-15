// Rosetta Code: Write to Windows event log - https://rosettacode.org/wiki/Write_to_Windows_event_log
// Transliterated from main_c.c (Rosetta Code has no V solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
#include <windows.h>

fn C.RegisterEventSourceA(server &char, source &char) voidptr
fn C.ReportEventA(h voidptr, kind u16, category u16, id u32, sid voidptr, num_strings u16, data_size u32, strings &&char, raw voidptr) int
fn C.DeregisterEventSource(h voidptr) int
fn C.GetLastError() u32

fn main() {
	source := 'WriteToWindowsEventLog'
	message := 'Rosetta Code example: write to the Windows event log'
	h := C.RegisterEventSourceA(unsafe { nil }, source.str)
	if h == unsafe { nil } {
		eprintln('RegisterEventSource failed: ${C.GetLastError()}')
		exit(1)
	}
	strings := [message.str]
	// EVENTLOG_INFORMATION_TYPE = 4, category 0, id 1000, no SID, 1 string, no raw data
	ok := C.ReportEventA(h, 4, 0, 1000, unsafe { nil }, 1, 0, strings.data, unsafe { nil })
	err := C.GetLastError()
	C.DeregisterEventSource(h)
	if ok == 0 {
		eprintln('ReportEvent failed: ${err}')
		exit(1)
	}
	println('Wrote event 1000 (Information) from source ${source} to the Windows Application log')
}
