;; Rosetta Code: Use another language to call a function - https://rosettacode.org/wiki/Use_another_language_to_call_a_function
;; Transliterated from main_c.c (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; D37: host.c (the task's C main) calls Query by starting this program: it reads the buffer capacity as a decimal line on stdin and prints the string and a newline if it fits, nothing if not. Stdin is read through WASI fd_read (file descriptor 0).
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "fd_read"
    (func $fd_read (param i32 i32 i32 i32) (result i32)))

  ;; Memory layout:
  ;;   0..7 iovec   8..11 byte count   64..  "Here am I\n" (10 bytes, data segment)   256..319 stdin line
  (memory (export "memory") 1)
  (data (i32.const 64) "Here am I\n")

  ;; query(capacity) -> 1 when "Here am I" (9 bytes) fits in the capacity, else 0
  (func $query (param $capacity i32) (result i32)
    (i32.ge_s (local.get $capacity) (i32.const 9)))

  (func (export "_start")
    (local $n i32) (local $i i32) (local $c i32) (local $size i32)
    ;; read the capacity line (decimal digits) from stdin
    (i32.store (i32.const 0) (i32.const 256))
    (i32.store (i32.const 4) (i32.const 64))
    (drop (call $fd_read (i32.const 0) (i32.const 0) (i32.const 1) (i32.const 8)))
    (local.set $n (i32.load (i32.const 8)))
    (block $done
      (loop $digits
        (br_if $done (i32.ge_u (local.get $i) (local.get $n)))
        (local.set $c (i32.load8_u (i32.add (i32.const 256) (local.get $i))))
        (br_if $done (i32.lt_u (local.get $c) (i32.const 48)))
        (br_if $done (i32.gt_u (local.get $c) (i32.const 57)))
        (local.set $size (i32.add (i32.mul (local.get $size) (i32.const 10)) (i32.sub (local.get $c) (i32.const 48))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $digits)))
    ;; no digits, or the string does not fit: print nothing
    (if (i32.eqz (local.get $i)) (then (return)))
    (if (call $query (local.get $size))
      (then
        (i32.store (i32.const 0) (i32.const 64))
        (i32.store (i32.const 4) (i32.const 10))
        (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))))))
