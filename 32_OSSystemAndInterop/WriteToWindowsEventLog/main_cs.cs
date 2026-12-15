// Rosetta Code: Write to Windows event log - https://rosettacode.org/wiki/Write_to_Windows_event_log
// Adapted from the Rosetta Code C# solution (GFDL 1.3), updated to call ReportEvent through P/Invoke: EventCreate and EventLog.CreateEventSource need administrator rights for a new source (D39). See ATTRIBUTION.md.
using System;
using System.Runtime.InteropServices;

const string source = "WriteToWindowsEventLog";
const string message = "Rosetta Code example: write to the Windows event log";

IntPtr h = NativeMethods.RegisterEventSourceW(null, source);
if (h == IntPtr.Zero)
{
    Console.Error.WriteLine($"RegisterEventSource failed: {Marshal.GetLastWin32Error()}");
    return 1;
}
// EVENTLOG_INFORMATION_TYPE = 4, category 0, id 1000, no SID, 1 string, no raw data
bool ok = NativeMethods.ReportEventW(h, 4, 0, 1000, IntPtr.Zero, 1, 0, new[] { message }, IntPtr.Zero);
int err = Marshal.GetLastWin32Error();
NativeMethods.DeregisterEventSource(h);
if (!ok)
{
    Console.Error.WriteLine($"ReportEvent failed: {err}");
    return 1;
}
Console.OutputEncoding = new System.Text.UTF8Encoding(false);
Console.WriteLine($"Wrote event 1000 (Information) from source {source} to the Windows Application log");
return 0;

static class NativeMethods
{
    [DllImport("advapi32.dll", CharSet = CharSet.Unicode, SetLastError = true)]
    public static extern IntPtr RegisterEventSourceW(string? serverName, string sourceName);

    [DllImport("advapi32.dll", CharSet = CharSet.Unicode, SetLastError = true)]
    public static extern bool ReportEventW(IntPtr h, ushort type, ushort category, uint eventId, IntPtr sid,
        ushort numStrings, uint dataSize, string[] strings, IntPtr rawData);

    [DllImport("advapi32.dll", SetLastError = true)]
    public static extern bool DeregisterEventSource(IntPtr h);
}
