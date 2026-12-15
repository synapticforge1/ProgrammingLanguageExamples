# Rosetta Code: Write to Windows event log - https://rosettacode.org/wiki/Write_to_Windows_event_log
# Adapted from the Rosetta Code Python solution (GFDL 1.3), updated to use ctypes instead of pywin32 (standard library only) and a source that needs no administrator rights (D39). See ATTRIBUTION.md.
import ctypes
import sys
from ctypes import wintypes

SOURCE = "WriteToWindowsEventLog"
MESSAGE = "Rosetta Code example: write to the Windows event log"
EVENTLOG_INFORMATION_TYPE = 4

advapi32 = ctypes.WinDLL("advapi32", use_last_error=True)
advapi32.RegisterEventSourceW.restype = wintypes.HANDLE
advapi32.RegisterEventSourceW.argtypes = [wintypes.LPCWSTR, wintypes.LPCWSTR]
advapi32.ReportEventW.restype = wintypes.BOOL
advapi32.ReportEventW.argtypes = [wintypes.HANDLE, wintypes.WORD, wintypes.WORD, wintypes.DWORD,
                                  wintypes.LPVOID, wintypes.WORD, wintypes.DWORD,
                                  ctypes.POINTER(wintypes.LPCWSTR), wintypes.LPVOID]
advapi32.DeregisterEventSource.argtypes = [wintypes.HANDLE]

handle = advapi32.RegisterEventSourceW(None, SOURCE)
if not handle:
    print("RegisterEventSource failed:", ctypes.get_last_error(), file=sys.stderr)
    sys.exit(1)
strings = (wintypes.LPCWSTR * 1)(MESSAGE)
ok = advapi32.ReportEventW(handle, EVENTLOG_INFORMATION_TYPE, 0, 1000, None, 1, 0, strings, None)
err = ctypes.get_last_error()
advapi32.DeregisterEventSource(handle)
if not ok:
    print("ReportEvent failed:", err, file=sys.stderr)
    sys.exit(1)
print(f"Wrote event 1000 (Information) from source {SOURCE} to the Windows Application log")
