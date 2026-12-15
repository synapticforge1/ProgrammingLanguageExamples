# Rosetta Code: Write to Windows event log - https://rosettacode.org/wiki/Write_to_Windows_event_log
# Transliterated from main_c.c (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Nu has no FFI, so the Win32 calls (RegisterEventSource / ReportEvent) run in a child powershell.exe.
let script = '
Add-Type -TypeDefinition @"
using System;
using System.Runtime.InteropServices;
public static class EventLogApi {
    [DllImport("advapi32.dll", CharSet = CharSet.Unicode, SetLastError = true)]
    public static extern IntPtr RegisterEventSourceW(string server, string source);
    [DllImport("advapi32.dll", CharSet = CharSet.Unicode, SetLastError = true)]
    public static extern bool ReportEventW(IntPtr h, ushort type, ushort category, uint id, IntPtr sid,
        ushort numStrings, uint dataSize, string[] strings, IntPtr raw);
    [DllImport("advapi32.dll")]
    public static extern bool DeregisterEventSource(IntPtr h);
}
"@
$h = [EventLogApi]::RegisterEventSourceW($null, "WriteToWindowsEventLog")
if ($h -eq [IntPtr]::Zero) { [Console]::Error.WriteLine("RegisterEventSource failed"); exit 1 }
$ok = [EventLogApi]::ReportEventW($h, 4, 0, 1000, [IntPtr]::Zero, 1, 0, @("Rosetta Code example: write to the Windows event log"), [IntPtr]::Zero)
[void][EventLogApi]::DeregisterEventSource($h)
if (-not $ok) { [Console]::Error.WriteLine("ReportEvent failed"); exit 1 }
'

let result = (^powershell.exe -NoProfile -NonInteractive -Command $script | complete)
if $result.exit_code != 0 {
    print -e $"powershell failed: ($result.stderr)"
    exit 1
}
print "Wrote event 1000 (Information) from source WriteToWindowsEventLog to the Windows Application log"
