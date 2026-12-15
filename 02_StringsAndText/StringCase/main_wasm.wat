;; Rosetta Code: String case - https://rosettacode.org/wiki/String_case
;; Transliterated from main_c.c (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI for output. Run: wasmtime run main_wasm.wat  (or wat2wasm first)
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7     iovec for fd_write      8..11  bytes-written result
  ;;   512..    "alphaBETA" (9)   544.. "fOo bAR" (7)   576.. "foo's bar" (9)
  ;;   4096..   output buffer (flushed once at the end)
  (global $out (mut i32) (i32.const 4096))
  (data (i32.const 512) "alphaBETA")
  (data (i32.const 544) "fOo bAR")
  (data (i32.const 576) "foo's bar")

  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  (func $flush
    (i32.store (i32.const 0) (i32.const 4096))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 4096)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 4096)))

  ;; ---- ASCII character helpers ----
  (func $is_upper (param $c i32) (result i32)
    (i32.and (i32.ge_u (local.get $c) (i32.const 65)) (i32.le_u (local.get $c) (i32.const 90))))
  (func $is_lower (param $c i32) (result i32)
    (i32.and (i32.ge_u (local.get $c) (i32.const 97)) (i32.le_u (local.get $c) (i32.const 122))))
  (func $is_alpha (param $c i32) (result i32)
    (i32.or (call $is_upper (local.get $c)) (call $is_lower (local.get $c))))
  (func $up (param $c i32) (result i32)
    (if (result i32) (call $is_lower (local.get $c))
      (then (i32.sub (local.get $c) (i32.const 32)))
      (else (local.get $c))))
  (func $low (param $c i32) (result i32)
    (if (result i32) (call $is_upper (local.get $c))
      (then (i32.add (local.get $c) (i32.const 32)))
      (else (local.get $c))))

  ;; Writes the string at $ptr (length $len) to the output buffer, converted by $mode:
  ;; 0 upper, 1 lower, 2 swapcase, 3 capitalize, 4 title (Python str.title), 5 capwords; then a newline.
  (func $emit (param $ptr i32) (param $len i32) (param $mode i32)
    (local $i i32) (local $c i32) (local $st i32) (local $a i32)
    (local.set $st (i32.const 1))   ;; capwords: at the start of a word; title: previous char not a letter => 0 below
    (if (i32.eq (local.get $mode) (i32.const 4)) (then (local.set $st (i32.const 0))))
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $i) (local.get $len)))
        (local.set $c (i32.load8_u (i32.add (local.get $ptr) (local.get $i))))
        (if (i32.eqz (local.get $mode))
          (then (local.set $c (call $up (local.get $c))))
          (else (if (i32.eq (local.get $mode) (i32.const 1))
            (then (local.set $c (call $low (local.get $c))))
            (else (if (i32.eq (local.get $mode) (i32.const 2))
              (then
                (if (call $is_upper (local.get $c))
                  (then (local.set $c (call $low (local.get $c))))
                  (else (local.set $c (call $up (local.get $c))))))
              (else (if (i32.eq (local.get $mode) (i32.const 3))
                (then
                  (if (i32.eqz (local.get $i))
                    (then (local.set $c (call $up (local.get $c))))
                    (else (local.set $c (call $low (local.get $c))))))
                (else (if (i32.eq (local.get $mode) (i32.const 4))
                  (then
                    (local.set $a (call $is_alpha (local.get $c)))
                    (if (local.get $a)
                      (then
                        (if (local.get $st)
                          (then (local.set $c (call $low (local.get $c))))
                          (else (local.set $c (call $up (local.get $c)))))))
                    (local.set $st (local.get $a)))
                  (else
                    ;; capwords
                    (if (i32.eq (local.get $c) (i32.const 32))
                      (then (local.set $st (i32.const 1)))
                      (else
                        (if (local.get $st)
                          (then (local.set $c (call $up (local.get $c))))
                          (else (local.set $c (call $low (local.get $c)))))
                        (local.set $st (i32.const 0))))))))))))))
        (call $putc (local.get $c))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next)))
    (call $putc (i32.const 10)))

  (func (export "_start")
    (call $emit (i32.const 512) (i32.const 9) (i32.const 0))
    (call $emit (i32.const 512) (i32.const 9) (i32.const 1))
    (call $emit (i32.const 512) (i32.const 9) (i32.const 2))
    (call $emit (i32.const 544) (i32.const 7) (i32.const 3))
    (call $emit (i32.const 544) (i32.const 7) (i32.const 4))
    (call $emit (i32.const 544) (i32.const 7) (i32.const 5))
    (call $emit (i32.const 576) (i32.const 9) (i32.const 4))
    (call $emit (i32.const 576) (i32.const 9) (i32.const 5))
    (call $flush)))
