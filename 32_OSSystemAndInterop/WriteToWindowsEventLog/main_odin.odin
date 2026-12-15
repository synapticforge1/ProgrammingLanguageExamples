// Rosetta Code: Write to Windows event log - https://rosettacode.org/wiki/Write_to_Windows_event_log
// Transliterated from main_c.c (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"
import "core:os"
import "core:sys/windows"

foreign import advapi32 "system:Advapi32.lib"

@(default_calling_convention = "system")
foreign advapi32 {
	RegisterEventSourceW :: proc(server: windows.LPCWSTR, source: windows.LPCWSTR) -> windows.HANDLE ---
	ReportEventW :: proc(h: windows.HANDLE, kind: windows.WORD, category: windows.WORD, id: windows.DWORD, sid: rawptr, num_strings: windows.WORD, data_size: windows.DWORD, strings: [^]windows.LPCWSTR, raw: rawptr) -> windows.BOOL ---
	DeregisterEventSource :: proc(h: windows.HANDLE) -> windows.BOOL ---
}

main :: proc() {
	source := "WriteToWindowsEventLog"
	message := "Rosetta Code example: write to the Windows event log"

	h := RegisterEventSourceW(nil, windows.utf8_to_wstring(source))
	if h == nil {
		fmt.eprintln("RegisterEventSource failed:", windows.GetLastError())
		os.exit(1)
	}
	strings := [1]windows.LPCWSTR{windows.utf8_to_wstring(message)}
	// EVENTLOG_INFORMATION_TYPE = 4, category 0, id 1000, no SID, 1 string, no raw data
	ok := ReportEventW(h, 4, 0, 1000, nil, 1, 0, raw_data(strings[:]), nil)
	err := windows.GetLastError()
	DeregisterEventSource(h)
	if !ok {
		fmt.eprintln("ReportEvent failed:", err)
		os.exit(1)
	}
	fmt.printfln("Wrote event 1000 (Information) from source %s to the Windows Application log", source)
}
