;; Rosetta Code: Call a function in a shared library - https://rosettacode.org/wiki/Call_a_function_in_a_shared_library
;; Transliterated from main_c.c (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; Exempt (D38): WASI cannot load a native shared library, so this is the task's internal fallback only (no library).
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))
  (memory (export "memory") 1)
  ;; 0..: "internal openimage opens path/to/image...\n" (43 bytes) at 16; "opened with handle " (19 bytes) at 80
  (data (i32.const 16) "internal openimage opens path/to/image...\n")
  (data (i32.const 80) "opened with handle ")
  (global $handle (mut i32) (i32.const 0))

  ;; write len bytes at ptr to fd (iovec at 512, nwritten at 520)
  (func $write (param $fd i32) (param $ptr i32) (param $len i32)
    (i32.store (i32.const 512) (local.get $ptr))
    (i32.store (i32.const 516) (local.get $len))
    (drop (call $fd_write (local.get $fd) (i32.const 512) (i32.const 1) (i32.const 520))))

  ;; the internal equivalent of openimage: reports on stderr, returns the next handle
  (func $myopenimage (result i32)
    (local $h i32)
    (call $write (i32.const 2) (i32.const 16) (i32.const 42))
    (local.set $h (global.get $handle))
    (global.set $handle (i32.add (local.get $h) (i32.const 1)))
    (local.get $h))

  ;; print a non-negative int and a newline
  (func $put_int_nl (param $n i32)
    (local $p i32)
    (local.set $p (i32.const 700))
    (i32.store8 (local.get $p) (i32.const 10))
    (loop $l
      (local.set $p (i32.sub (local.get $p) (i32.const 1)))
      (i32.store8 (local.get $p)
        (i32.add (i32.const 48) (i32.rem_u (local.get $n) (i32.const 10))))
      (local.set $n (i32.div_u (local.get $n) (i32.const 10)))
      (br_if $l (local.get $n)))
    (call $write (i32.const 1) (local.get $p) (i32.sub (i32.const 701) (local.get $p))))

  (func (export "_start")
    (local $h i32)
    (local.set $h (call $myopenimage))
    (call $write (i32.const 1) (i32.const 80) (i32.const 19))
    (call $put_int_nl (local.get $h)))
)
