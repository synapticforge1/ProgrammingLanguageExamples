// Rosetta Code: Write to Windows event log - https://rosettacode.org/wiki/Write_to_Windows_event_log
// Adapted from the Rosetta Code Rust solution (GFDL 1.3), updated to plain extern "system" bindings (no windows crate) and a source that needs no administrator rights (D39). See ATTRIBUTION.md.
use std::ffi::c_void;
use std::process::exit;

#[link(name = "advapi32")]
unsafe extern "system" {
    fn RegisterEventSourceW(server: *const u16, source: *const u16) -> *mut c_void;
    fn ReportEventW(
        h: *mut c_void,
        kind: u16,
        category: u16,
        id: u32,
        sid: *const c_void,
        num_strings: u16,
        data_size: u32,
        strings: *const *const u16,
        raw: *const c_void,
    ) -> i32;
    fn DeregisterEventSource(h: *mut c_void) -> i32;
}

fn wide(s: &str) -> Vec<u16> {
    s.encode_utf16().chain(std::iter::once(0)).collect()
}

fn main() {
    let source = "WriteToWindowsEventLog";
    let message = wide("Rosetta Code example: write to the Windows event log");
    let src = wide(source);
    unsafe {
        let h = RegisterEventSourceW(std::ptr::null(), src.as_ptr());
        if h.is_null() {
            eprintln!("RegisterEventSource failed: {}", std::io::Error::last_os_error());
            exit(1);
        }
        let strings = [message.as_ptr()];
        // EVENTLOG_INFORMATION_TYPE = 4, category 0, id 1000
        let ok = ReportEventW(h, 4, 0, 1000, std::ptr::null(), 1, 0, strings.as_ptr(), std::ptr::null());
        let err = std::io::Error::last_os_error();
        DeregisterEventSource(h);
        if ok == 0 {
            eprintln!("ReportEvent failed: {err}");
            exit(1);
        }
    }
    println!("Wrote event 1000 (Information) from source {source} to the Windows Application log");
}
