// Rosetta Code: Write to Windows event log - https://rosettacode.org/wiki/Write_to_Windows_event_log
// Adapted from the Rosetta Code C solution (GFDL 1.3), updated to call ReportEvent: EventCreate needs administrator rights for a new source (D39). See ATTRIBUTION.md.
// The Win32 functions are loaded at run time so `zig run main_c.c -lc` needs no import library.
#include <stdio.h>
#include <stdlib.h>
#include <windows.h>

typedef HANDLE (WINAPI *RegisterFn)(LPCSTR, LPCSTR);
typedef BOOL (WINAPI *ReportFn)(HANDLE, WORD, WORD, DWORD, PSID, WORD, DWORD, LPCSTR *, LPVOID);
typedef BOOL (WINAPI *DeregisterFn)(HANDLE);

int main(void) {
    const char *source = "WriteToWindowsEventLog";
    const char *message = "Rosetta Code example: write to the Windows event log";
    HMODULE adv = LoadLibraryA("advapi32.dll");
    RegisterFn reg = (RegisterFn)GetProcAddress(adv, "RegisterEventSourceA");
    ReportFn report = (ReportFn)GetProcAddress(adv, "ReportEventA");
    DeregisterFn dereg = (DeregisterFn)GetProcAddress(adv, "DeregisterEventSource");

    HANDLE h = reg(NULL, source);
    if (h == NULL) {
        fprintf(stderr, "RegisterEventSource failed: %lu\n", GetLastError());
        return 1;
    }
    const char *strings[1] = { message };
    BOOL ok = report(h, EVENTLOG_INFORMATION_TYPE, 0, 1000, NULL, 1, 0, strings, NULL);
    DWORD err = GetLastError();
    dereg(h);
    if (!ok) {
        fprintf(stderr, "ReportEvent failed: %lu\n", err);
        return 1;
    }
    printf("Wrote event 1000 (Information) from source %s to the Windows Application log\n", source);
    return 0;
}
