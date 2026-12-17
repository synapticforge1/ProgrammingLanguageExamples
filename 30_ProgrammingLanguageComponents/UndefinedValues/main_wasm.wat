;; Rosetta Code: Undefined values - https://rosettacode.org/wiki/Undefined_values
;; Transliterated from main_c.c (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly has no null or undefined value for numbers; the program keeps the "name" as a pointer into linear
;; memory (0 = undefined), the same way main_c.c does. Output goes through WASI fd_write.
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))
  (memory (export "memory") 1)

  ;; 0..7 iovec, 8..11 bytes written; 16.. message pieces
  (data (i32.const 16) "name is undefined at ")   ;; 21 bytes
  (data (i32.const 48) "first")                    ;; 5
  (data (i32.const 56) "second")                   ;; 6
  (data (i32.const 64) "third")                    ;; 5
  (data (i32.const 72) "fourth")                   ;; 6
  (data (i32.const 80) " check\0a")                ;; 7
  (data (i32.const 96) "Done\0a")                  ;; 5
  (data (i32.const 112) "Chocolate")               ;; the string value, stored at 112

  (global $name (mut i32) (i32.const 0))           ;; 0 = undefined, else the address of the value

  (func $write (param $ptr i32) (param $len i32)
    (i32.store (i32.const 0) (local.get $ptr))
    (i32.store (i32.const 4) (local.get $len))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8))))

  (func $check (param $which i32) (param $len i32)
    (if (i32.eqz (global.get $name))
      (then
        (call $write (i32.const 16) (i32.const 21))
        (call $write (local.get $which) (local.get $len))
        (call $write (i32.const 80) (i32.const 7)))))

  (func (export "_start")
    (call $check (i32.const 48) (i32.const 5))
    (global.set $name (i32.const 112))             ;; "Chocolate"
    (call $check (i32.const 56) (i32.const 6))
    (global.set $name (i32.const 0))               ;; removed
    (call $check (i32.const 64) (i32.const 5))
    (i32.store (i32.const 128) (i32.const 42))     ;; the int 42
    (global.set $name (i32.const 128))
    (call $check (i32.const 72) (i32.const 6))
    (call $write (i32.const 96) (i32.const 5)))
)
