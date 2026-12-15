// Rosetta Code: Write to Windows event log - https://rosettacode.org/wiki/Write_to_Windows_event_log
// Adapted from the Rosetta Code D solution (GFDL 1.3), updated to call ReportEvent: EventCreate needs administrator rights for a new source (D39). See ATTRIBUTION.md.
import core.sys.windows.windows;
import std.stdio;
import std.utf : toUTF16z;

pragma(lib, "advapi32");

extern (Windows) nothrow @nogc
{
    HANDLE RegisterEventSourceW(const(wchar)* server, const(wchar)* source);
    BOOL ReportEventW(HANDLE h, WORD type, WORD category, DWORD id, PSID sid, WORD numStrings,
                      DWORD dataSize, const(wchar)** strings, void* rawData);
    BOOL DeregisterEventSource(HANDLE h);
}

int main()
{
    enum source = "WriteToWindowsEventLog";
    enum message = "Rosetta Code example: write to the Windows event log";

    HANDLE h = RegisterEventSourceW(null, source.toUTF16z);
    if (h is null)
    {
        stderr.writeln("RegisterEventSource failed: ", GetLastError());
        return 1;
    }
    const(wchar)*[1] strings = [message.toUTF16z];
    // EVENTLOG_INFORMATION_TYPE = 4, category 0, id 1000, no SID, 1 string, no raw data
    BOOL ok = ReportEventW(h, 4, 0, 1000, null, 1, 0, strings.ptr, null);
    DWORD err = GetLastError();
    DeregisterEventSource(h);
    if (!ok)
    {
        stderr.writeln("ReportEvent failed: ", err);
        return 1;
    }
    writeln("Wrote event 1000 (Information) from source ", source, " to the Windows Application log");
    return 0;
}
