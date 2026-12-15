// Rosetta Code: Write to Windows event log - https://rosettacode.org/wiki/Write_to_Windows_event_log
// Adapted from the Rosetta Code C++ solution (GFDL 1.3), updated to call ReportEvent: EventCreate needs administrator rights for a new source (D39). See ATTRIBUTION.md.
// The Win32 functions are loaded at run time so `zig run main_cpp.cpp -lc++` needs no import library.
#include <iostream>
#include <windows.h>

using RegisterFn = HANDLE(WINAPI *)(LPCSTR, LPCSTR);
using ReportFn = BOOL(WINAPI *)(HANDLE, WORD, WORD, DWORD, PSID, WORD, DWORD, LPCSTR *, LPVOID);
using DeregisterFn = BOOL(WINAPI *)(HANDLE);

int main() {
    const char *source = "WriteToWindowsEventLog";
    const char *message = "Rosetta Code example: write to the Windows event log";
    HMODULE adv = LoadLibraryA("advapi32.dll");
    auto reg = reinterpret_cast<RegisterFn>(GetProcAddress(adv, "RegisterEventSourceA"));
    auto report = reinterpret_cast<ReportFn>(GetProcAddress(adv, "ReportEventA"));
    auto dereg = reinterpret_cast<DeregisterFn>(GetProcAddress(adv, "DeregisterEventSource"));

    HANDLE h = reg(nullptr, source);
    if (h == nullptr) {
        std::cerr << "RegisterEventSource failed: " << GetLastError() << "\n";
        return 1;
    }
    const char *strings[1] = {message};
    BOOL ok = report(h, EVENTLOG_INFORMATION_TYPE, 0, 1000, nullptr, 1, 0, strings, nullptr);
    DWORD err = GetLastError();
    dereg(h);
    if (!ok) {
        std::cerr << "ReportEvent failed: " << err << "\n";
        return 1;
    }
    std::cout << "Wrote event 1000 (Information) from source " << source << " to the Windows Application log\n";
    return 0;
}
