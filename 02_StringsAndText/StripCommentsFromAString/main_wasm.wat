;; Rosetta Code: Strip comments from a string - https://rosettacode.org/wiki/Strip_comments_from_a_string
;; Transliterated from main_py.py (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI for output. Run: wasmtime run main_wasm.wat  (or wat2wasm first)
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7     iovec for fd_write      8..11  bytes-written result
  ;;   1024..   the input line (28 bytes)   1100  markers ";#" (2 bytes)   1110  markers "!" (1 byte)
  ;;   4096..   output buffer (flushed once at the end)
  (global $out (mut i32) (i32.const 4096))
  (data (i32.const 1024) "apples ; pears # and bananas")
  (data (i32.const 1100) ";#")
  (data (i32.const 1110) "!")

  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  (func $flush
    (i32.store (i32.const 0) (i32.const 4096))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 4096)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 4096)))

  ;; Cut the line at the first marker (the same as cutting at each marker in turn),
  ;; trim whitespace at both ends and print it with a newline.
  (func $remove_comments (param $line i32) (param $len i32) (param $sep i32) (param $nsep i32)
    (local $i i32) (local $j i32) (local $end i32) (local $start i32) (local $c i32)
    (local.set $end (local.get $len))
    (block $found
      (loop $scan
        (br_if $found (i32.ge_u (local.get $i) (local.get $len)))
        (local.set $c (i32.load8_u (i32.add (local.get $line) (local.get $i))))
        (local.set $j (i32.const 0))
        (block $nomatch
          (loop $each
            (br_if $nomatch (i32.ge_u (local.get $j) (local.get $nsep)))
            (if (i32.eq (local.get $c) (i32.load8_u (i32.add (local.get $sep) (local.get $j))))
              (then
                (local.set $end (local.get $i))
                (br $found)))
            (local.set $j (i32.add (local.get $j) (i32.const 1)))
            (br $each)))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $scan)))
    ;; trim the front
    (block $fdone
      (loop $front
        (br_if $fdone (i32.ge_u (local.get $start) (local.get $end)))
        (br_if $fdone (i32.gt_u (i32.load8_u (i32.add (local.get $line) (local.get $start))) (i32.const 32)))
        (local.set $start (i32.add (local.get $start) (i32.const 1)))
        (br $front)))
    ;; trim the back
    (block $bdone
      (loop $back
        (br_if $bdone (i32.le_u (local.get $end) (local.get $start)))
        (br_if $bdone (i32.gt_u (i32.load8_u (i32.add (local.get $line) (i32.sub (local.get $end) (i32.const 1)))) (i32.const 32)))
        (local.set $end (i32.sub (local.get $end) (i32.const 1)))
        (br $back)))
    ;; print
    (block $pdone
      (loop $print
        (br_if $pdone (i32.ge_u (local.get $start) (local.get $end)))
        (call $putc (i32.load8_u (i32.add (local.get $line) (local.get $start))))
        (local.set $start (i32.add (local.get $start) (i32.const 1)))
        (br $print)))
    (call $putc (i32.const 10)))

  (func $main (export "_start")
    (call $remove_comments (i32.const 1024) (i32.const 28) (i32.const 1100) (i32.const 2))
    (call $remove_comments (i32.const 1024) (i32.const 28) (i32.const 1110) (i32.const 1))
    (call $flush))
)
