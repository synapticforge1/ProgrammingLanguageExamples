// Rosetta Code: Write to Windows event log - https://rosettacode.org/wiki/Write_to_Windows_event_log
// Adapted from the Rosetta Code Go solution (GFDL 1.3), updated to call ReportEvent: EventCreate needs administrator rights for a new source (D39). See ATTRIBUTION.md.
package main

import (
	"fmt"
	"os"
	"syscall"
	"unsafe"
)

func main() {
	const source = "WriteToWindowsEventLog"
	const message = "Rosetta Code example: write to the Windows event log"

	adv := syscall.NewLazyDLL("advapi32.dll")
	register := adv.NewProc("RegisterEventSourceW")
	report := adv.NewProc("ReportEventW")
	deregister := adv.NewProc("DeregisterEventSource")

	src, _ := syscall.UTF16PtrFromString(source)
	msg, _ := syscall.UTF16PtrFromString(message)
	h, _, err := register.Call(0, uintptr(unsafe.Pointer(src)))
	if h == 0 {
		fmt.Fprintln(os.Stderr, "RegisterEventSource failed:", err)
		os.Exit(1)
	}
	strs := []*uint16{msg}
	// ReportEvent(h, EVENTLOG_INFORMATION_TYPE, category 0, id 1000, no SID, 1 string, no raw data)
	ok, _, err := report.Call(h, 4, 0, 1000, 0, 1, 0, uintptr(unsafe.Pointer(&strs[0])), 0)
	deregister.Call(h)
	if ok == 0 {
		fmt.Fprintln(os.Stderr, "ReportEvent failed:", err)
		os.Exit(1)
	}
	fmt.Printf("Wrote event 1000 (Information) from source %s to the Windows Application log\n", source)
}
