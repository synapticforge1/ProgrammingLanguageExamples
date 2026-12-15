// Rosetta Code: Write to Windows event log - https://rosettacode.org/wiki/Write_to_Windows_event_log
// Transliterated from main_c.c (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Vala runs inside WSL, so it reaches the Windows event log through WSL interop: it starts powershell.exe,
// which makes the Win32 calls (RegisterEventSource / ReportEvent).
void main() {
	string script = """
Add-Type -TypeDefinition @'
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
""";
	string[] argv = {
		"/mnt/c/Windows/System32/WindowsPowerShell/v1.0/powershell.exe",
		"-NoProfile", "-NonInteractive", "-Command", script
	};
	try {
		string std_out;
		string std_err;
		int status;
		Process.spawn_sync(null, argv, null, SpawnFlags.SEARCH_PATH, null, out std_out, out std_err, out status);
		if (status != 0) {
			stderr.printf("powershell.exe failed: %s\n", std_err);
			Process.exit(1);
		}
	} catch (SpawnError e) {
		stderr.printf("cannot start powershell.exe: %s\n", e.message);
		Process.exit(1);
	}
	print("Wrote event 1000 (Information) from source WriteToWindowsEventLog to the Windows Application log\n");
}
