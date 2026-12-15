;; Rosetta Code: Strip whitespace from a string/Top and tail - https://rosettacode.org/wiki/Strip_whitespace_from_a_string/Top_and_tail
;; Transliterated from main_c.c (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI for output. Run: wasmtime run main_wasm.wat  (or wat2wasm first)
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7     iovec for fd_write      8..11  bytes-written result
  ;;   1024..   the test string (36 bytes)
  ;;   4096..   output buffer (flushed once at the end)
  (global $out (mut i32) (i32.const 4096))

  (data (i32.const 1024) " \t \r \n String with spaces  \t  \r  \n  ")

  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  ;; space, \t, \n, \v, \f, \r
  (func $is_ws (param $c i32) (result i32)
    (i32.or
      (i32.eq (local.get $c) (i32.const 32))
      (i32.and
        (i32.ge_u (local.get $c) (i32.const 9))
        (i32.le_u (local.get $c) (i32.const 13)))))

  ;; print '<s>' with \t \r \n shown as escapes, then a newline
  (func $show (param $ptr i32) (param $len i32) (local $i i32) (local $c i32)
    (call $putc (i32.const 39))
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $i) (local.get $len)))
        (local.set $c (i32.load8_u (i32.add (local.get $ptr) (local.get $i))))
        (if (i32.eq (local.get $c) (i32.const 9))
          (then (call $putc (i32.const 92)) (call $putc (i32.const 116)))
          (else (if (i32.eq (local.get $c) (i32.const 13))
            (then (call $putc (i32.const 92)) (call $putc (i32.const 114)))
            (else (if (i32.eq (local.get $c) (i32.const 10))
              (then (call $putc (i32.const 92)) (call $putc (i32.const 110)))
              (else (call $putc (local.get $c))))))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next)))
    (call $putc (i32.const 39))
    (call $putc (i32.const 10)))

  ;; number of leading whitespace bytes
  (func $lead (param $ptr i32) (param $len i32) (result i32) (local $i i32)
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $i) (local.get $len)))
        (br_if $done (i32.eqz (call $is_ws (i32.load8_u (i32.add (local.get $ptr) (local.get $i))))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next)))
    (local.get $i))

  ;; length after dropping trailing whitespace
  (func $rlen (param $ptr i32) (param $len i32) (result i32)
    (block $done
      (loop $next
        (br_if $done (i32.eqz (local.get $len)))
        (br_if $done (i32.eqz (call $is_ws
          (i32.load8_u (i32.add (local.get $ptr) (i32.sub (local.get $len) (i32.const 1)))))))
        (local.set $len (i32.sub (local.get $len) (i32.const 1)))
        (br $next)))
    (local.get $len))

  (func $flush
    (i32.store (i32.const 0) (i32.const 4096))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 4096)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 4096)))

  (func $main (export "_start")
    (local $len i32) (local $l i32) (local $r i32)
    (local.set $len (i32.const 36))
    (local.set $l (call $lead (i32.const 1024) (local.get $len)))
    (local.set $r (call $rlen (i32.const 1024) (local.get $len)))
    (call $show (i32.const 1024) (local.get $len))
    ;; left stripped
    (call $show (i32.add (i32.const 1024) (local.get $l)) (i32.sub (local.get $len) (local.get $l)))
    ;; right stripped
    (call $show (i32.const 1024) (local.get $r))
    ;; both
    (call $show (i32.add (i32.const 1024) (local.get $l)) (i32.sub (local.get $r) (local.get $l)))
    (call $flush))
)
