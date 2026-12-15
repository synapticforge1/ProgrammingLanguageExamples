// Rosetta Code: Write to Windows event log - https://rosettacode.org/wiki/Write_to_Windows_event_log
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// advapi32 is loaded at run time (LoadLibrary), because compile-run links only kernel32 and the C runtime.
module write_event_log;
import std::io;

extern fn void* _load_library(char* name) @cname("LoadLibraryA");
extern fn void* _get_proc_address(void* lib, char* name) @cname("GetProcAddress");

alias RegisterFn = fn void*(char* server, char* source);
alias ReportFn = fn int(void* h, ushort kind, ushort category, uint id, void* sid, ushort num_strings, uint data_size, char** strings, void* raw);
alias DeregisterFn = fn int(void* h);

fn int main()
{
	String source = "WriteToWindowsEventLog";
	String message = "Rosetta Code example: write to the Windows event log";

	void* adv = _load_library("advapi32.dll");
	RegisterFn register_source = (RegisterFn)_get_proc_address(adv, "RegisterEventSourceA");
	ReportFn report = (ReportFn)_get_proc_address(adv, "ReportEventA");
	DeregisterFn deregister = (DeregisterFn)_get_proc_address(adv, "DeregisterEventSource");

	void* h = register_source(null, source.zstr_tcopy());
	if (!h)
	{
		io::eprintn("RegisterEventSource failed");
		return 1;
	}
	char*[1] strings = { message.zstr_tcopy() };
	// EVENTLOG_INFORMATION_TYPE = 4, category 0, id 1000, no SID, 1 string, no raw data
	int ok = report(h, 4, 0, 1000, null, 1, 0, &strings, null);
	deregister(h);
	if (!ok)
	{
		io::eprintn("ReportEvent failed");
		return 1;
	}
	io::printfn("Wrote event 1000 (Information) from source %s to the Windows Application log", source);
	return 0;
}
