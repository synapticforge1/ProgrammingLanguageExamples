;; Original benchmark from this collection (not a Rosetta Code task): Looping
;; Transliterated from main_py.py. WebAssembly text format using WASI: the string is built as bytes in linear memory.
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))
  (import "wasi_snapshot_preview1" "clock_time_get"
    (func $clock_time_get (param i32 i64 i32) (result i32)))

  ;; 130 pages = 8.5 MB; the string needs 6,888,896 bytes from offset 4096, the summary follows it.
  (memory (export "memory") 130)
  ;; Memory layout:
  ;;   0..7     iovec for fd_write      8..11  bytes-written result
  ;;   16..63   scratch for int->text   128..135 clock_time_get result
  ;;   256..    text pieces (data segments below)
  ;;   4096..   the built string; the summary text is appended after it
  (global $out (mut i32) (i32.const 4096))

  (data (i32.const 256) "Built a string of ")   ;; 18 bytes
  (data (i32.const 288) " numbers: ")           ;; 10 bytes
  (data (i32.const 320) " characters\n")        ;; 12 bytes
  (data (i32.const 352) "Last number: ")        ;; 13 bytes
  (data (i32.const 384) " milli-s\n")           ;; 9 bytes

  ;; ---- output helpers ----
  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  (func $put_str (param $p i32) (param $n i32)
    (block $done
      (loop $next
        (br_if $done (i32.eqz (local.get $n)))
        (call $putc (i32.load8_u (local.get $p)))
        (local.set $p (i32.add (local.get $p) (i32.const 1)))
        (local.set $n (i32.sub (local.get $n) (i32.const 1)))
        (br $next))))

  (func $put_int (param $v i32) (local $p i32)
    (local.set $p (i32.const 64))
    (loop $digits
      (local.set $p (i32.sub (local.get $p) (i32.const 1)))
      (i32.store8 (local.get $p)
        (i32.add (i32.const 48) (i32.rem_u (local.get $v) (i32.const 10))))
      (local.set $v (i32.div_u (local.get $v) (i32.const 10)))
      (br_if $digits (i32.ne (local.get $v) (i32.const 0))))
    (loop $emit
      (call $putc (i32.load8_u (local.get $p)))
      (local.set $p (i32.add (local.get $p) (i32.const 1)))
      (br_if $emit (i32.lt_u (local.get $p) (i32.const 64)))))

  ;; write bytes [$p, $p+$n) to file descriptor $fd
  (func $write (param $fd i32) (param $p i32) (param $n i32)
    (i32.store (i32.const 0) (local.get $p))
    (i32.store (i32.const 4) (local.get $n))
    (drop (call $fd_write (local.get $fd) (i32.const 0) (i32.const 1) (i32.const 8))))

  (func $now (result i64)
    (drop (call $clock_time_get (i32.const 1) (i64.const 1) (i32.const 128))) ;; monotonic clock, ns
    (i64.load (i32.const 128)))

  (func $main (export "_start")
    (local $t0 i64) (local $ms i32) (local $i i32) (local $len i32) (local $count i32)
    (local $p i32) (local $end i32) (local $first i32) (local $sbase i32)

    ;; ---- build the string: "1 2 3 ... 1000000 " ----
    (local.set $t0 (call $now))
    (local.set $i (i32.const 1))
    (loop $build
      (call $put_int (local.get $i))
      (call $putc (i32.const 32))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $build (i32.le_u (local.get $i) (i32.const 1000000))))
    (local.set $ms (i32.wrap_i64
      (i64.div_u (i64.sub (call $now) (local.get $t0)) (i64.const 1000000))))

    ;; ---- read the summary back from the built string ----
    (local.set $len (i32.sub (global.get $out) (i32.const 4096)))
    (local.set $p (i32.const 4096))
    (loop $scan
      (if (i32.eq (i32.load8_u (local.get $p)) (i32.const 32))
        (then (local.set $count (i32.add (local.get $count) (i32.const 1)))))
      (local.set $p (i32.add (local.get $p) (i32.const 1)))
      (br_if $scan (i32.lt_u (local.get $p) (global.get $out))))
    ;; the last number lies between the last-but-one space and the trailing space
    (local.set $end (i32.sub (global.get $out) (i32.const 1)))
    (local.set $first (local.get $end))
    (block $found
      (loop $back
        (br_if $found (i32.le_u (local.get $first) (i32.const 4096)))
        (br_if $found (i32.eq (i32.load8_u (i32.sub (local.get $first) (i32.const 1))) (i32.const 32)))
        (local.set $first (i32.sub (local.get $first) (i32.const 1)))
        (br $back)))

    ;; ---- timing to stderr (fd 2) ----
    (local.set $sbase (global.get $out))
    (call $put_int (local.get $ms))
    (call $put_str (i32.const 384) (i32.const 9))
    (call $write (i32.const 2) (local.get $sbase) (i32.sub (global.get $out) (local.get $sbase)))

    ;; ---- summary to stdout (fd 1) ----
    (local.set $sbase (global.get $out))
    (call $put_str (i32.const 256) (i32.const 18))
    (call $put_int (local.get $count))
    (call $put_str (i32.const 288) (i32.const 10))
    (call $put_int (local.get $len))
    (call $put_str (i32.const 320) (i32.const 12))
    (call $put_str (i32.const 352) (i32.const 13))
    (call $put_str (local.get $first) (i32.sub (local.get $end) (local.get $first)))
    (call $putc (i32.const 10))
    (call $write (i32.const 1) (local.get $sbase) (i32.sub (global.get $out) (local.get $sbase))))
)
