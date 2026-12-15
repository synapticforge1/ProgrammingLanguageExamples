;; Rosetta Code: Program termination - https://rosettacode.org/wiki/Program_termination
;; Transliterated from main_c.c (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WASI preview 1 has no exit hooks (no atexit), so this shows only the early exit: the cleanup lines are written by a
;; $cleanup function called just before wasi proc_exit(0), and the string written after proc_exit is never reached.
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "proc_exit"
    (func $proc_exit (param i32)))

  (memory (export "memory") 1)
  (data (i32.const 16) "The program is running\0a")                              ;; 23 bytes
  (data (i32.const 48) "A problem occurred: exiting early with status 0\0a")    ;; 48 bytes
  (data (i32.const 112) "Cleanup: exit handler ran\0a")                          ;; 26 bytes
  (data (i32.const 144) "This line won't be printed\0a")                         ;; 27 bytes

  (func $put (param $ptr i32) (param $len i32)
    (i32.store (i32.const 0) (local.get $ptr))
    (i32.store (i32.const 4) (local.get $len))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8))))

  (func $cleanup
    (call $put (i32.const 112) (i32.const 26)))

  (func (export "_start")
    (local $problem i32)
    (local.set $problem (i32.const 1))
    (call $put (i32.const 16) (i32.const 23))
    (if (local.get $problem)
      (then
        (call $put (i32.const 48) (i32.const 48))
        (call $cleanup)
        (call $proc_exit (i32.const 0))))
    (call $put (i32.const 144) (i32.const 27)))
)
