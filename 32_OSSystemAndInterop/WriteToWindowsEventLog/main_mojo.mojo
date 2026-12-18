# Rosetta Code: Write to Windows event log - https://rosettacode.org/wiki/Write_to_Windows_event_log
# Transliterated from main_swift.swift (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Mojo runs inside WSL, so it reaches the Windows event log through WSL interop: it starts powershell.exe (std.subprocess.run,
# which gives no exit status, so the shell command echoes it), which makes the Win32 calls (RegisterEventSource / ReportEvent).
# The script is passed as -EncodedCommand (base64 of UTF-16LE) to avoid shell quoting.
from std.subprocess import run
from std.base64 import b64encode
from std.sys import stderr

comptime script = """Add-Type -TypeDefinition @'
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
'@
$h = [EventLogApi]::RegisterEventSourceW($null, 'WriteToWindowsEventLog')
if ($h -eq [IntPtr]::Zero) { [Console]::Error.WriteLine('RegisterEventSource failed'); exit 1 }
$ok = [EventLogApi]::ReportEventW($h, 4, 0, 1000, [IntPtr]::Zero, 1, 0, @('Rosetta Code example: write to the Windows event log'), [IntPtr]::Zero)
[void][EventLogApi]::DeregisterEventSource($h)
if (-not $ok) { [Console]::Error.WriteLine('ReportEvent failed'); exit 1 }
"""


def main() raises:
    var utf16 = List[UInt8]()
    for b in script.as_bytes():  # the script is ASCII, so UTF-16LE is each byte plus a zero byte
        utf16.append(b)
        utf16.append(0)
    var encoded = b64encode(Span(utf16))
    var cmd = (
        "/mnt/c/Windows/System32/WindowsPowerShell/v1.0/powershell.exe -NoProfile -NonInteractive"
        " -EncodedCommand " + encoded + " 2>&1 </dev/null; echo \"exit=$?\""
    )
    var out = run(cmd)
    if not out.rstrip().endswith("exit=0"):
        print("powershell.exe failed: " + out, file=stderr)
        raise Error("powershell.exe failed")
    print("Wrote event 1000 (Information) from source WriteToWindowsEventLog to the Windows Application log")
