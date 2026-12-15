;; Rosetta Code: Write to Windows event log - https://rosettacode.org/wiki/Write_to_Windows_event_log
;; Transliterated from main_c.c (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; Exempt (D39): WASI has no Win32 API or child processes, so nothing can be written to the Windows event log.
;; This version prints the event record the other languages write (it is not written anywhere).
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; 0..7 iovec  8..11 bytes written  64.. the text
  (data (i32.const 64) "Event record, not written (no Win32 under WASI): log=Application source=WriteToWindowsEventLog type=Information id=1000 message=\22Rosetta Code example: write to the Windows event log\22\0a")

  (func $main (export "_start")
    (i32.store (i32.const 0) (i32.const 64))
    (i32.store (i32.const 4) (i32.const 183))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8))))
)
