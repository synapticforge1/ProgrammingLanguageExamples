;; Rosetta Code: Executable library - https://rosettacode.org/wiki/Executable_library
;; Transliterated from main_c.c (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; Single file (D42): this one file holds both parts of the task, the hailstone library functions with their own demo, and the client that uses them.
;; WebAssembly text format using WASI for output. Run: wasmtime run main_wasm.wat  (or wat2wasm first)
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7      iovec for fd_write      8..11  bytes-written result
  ;;   16..63    scratch for int->text   1024..5023  the sequence buffer (1000 i32)
  ;;   6144..    zero-terminated strings, one per 128 bytes
  ;;   12288..16287  frequency table by sequence length (1000 i32)
  ;;   32768..   output buffer (flushed once at the end)
  (global $out (mut i32) (i32.const 32768))

  (data (i32.const 6144) "hailstone(27) has \00")
  (data (i32.const 6272) " elements, starts with \00")
  (data (i32.const 6400) " and ends with \00")
  (data (i32.const 6528) ".\nMaximum length \00")
  (data (i32.const 6656) " was found for hailstone(\00")
  (data (i32.const 6784) ") for numbers <100,000\n\00")
  (data (i32.const 6912) "The length of hailstone sequence that is most common for\nhailstone(n) where 1<=n<100000, is \00")
  (data (i32.const 7040) ". It occurs \00")
  (data (i32.const 7168) " times.\n\00")

  ;; ---- output helpers ----
  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  (func $put_cstr (param $p i32) (local $c i32)
    (block $done
      (loop $next
        (local.set $c (i32.load8_u (local.get $p)))
        (br_if $done (i32.eqz (local.get $c)))
        (call $putc (local.get $c))
        (local.set $p (i32.add (local.get $p) (i32.const 1)))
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

  (func $flush
    (i32.store (i32.const 0) (i32.const 32768))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 32768)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 32768)))

  ;; ---- the library ----
  ;; Fills the sequence buffer with the hailstone sequence of n and returns its length.
  (func $hailstone (param $n i32) (result i32) (local $len i32)
    (loop $l
      (i32.store (i32.add (i32.const 1024) (i32.shl (local.get $len) (i32.const 2))) (local.get $n))
      (local.set $len (i32.add (local.get $len) (i32.const 1)))
      (if (i32.gt_u (local.get $n) (i32.const 1))
        (then
          (if (i32.and (local.get $n) (i32.const 1))
            (then (local.set $n (i32.add (i32.mul (local.get $n) (i32.const 3)) (i32.const 1))))
            (else (local.set $n (i32.shr_u (local.get $n) (i32.const 1)))))
          (br $l))))
    (local.get $len))

  (func $seq_at (param $i i32) (result i32)
    (i32.load (i32.add (i32.const 1024) (i32.shl (local.get $i) (i32.const 2)))))

  ;; prints "[a, b, c, d]" for four sequence elements starting at index first
  (func $put_list4 (param $first i32) (local $k i32)
    (call $putc (i32.const 91)) ;; '['
    (loop $next
      (if (i32.gt_u (local.get $k) (i32.const 0))
        (then (call $putc (i32.const 44)) (call $putc (i32.const 32)))) ;; ', '
      (call $put_int (call $seq_at (i32.add (local.get $first) (local.get $k))))
      (local.set $k (i32.add (local.get $k) (i32.const 1)))
      (br_if $next (i32.lt_u (local.get $k) (i32.const 4))))
    (call $putc (i32.const 93))) ;; ']'

  ;; The library's own demo.
  (func $library_main (local $len i32) (local $i i32) (local $l i32) (local $max_len i32) (local $max_n i32)
    (local.set $len (call $hailstone (i32.const 27)))
    (call $put_cstr (i32.const 6144))
    (call $put_int (local.get $len))
    (call $put_cstr (i32.const 6272))
    (call $put_list4 (i32.const 0))
    (call $put_cstr (i32.const 6400))
    (call $put_list4 (i32.sub (local.get $len) (i32.const 4)))
    (local.set $i (i32.const 1))
    (loop $scan
      (local.set $l (call $hailstone (local.get $i)))
      (if (i32.gt_u (local.get $l) (local.get $max_len))
        (then (local.set $max_len (local.get $l)) (local.set $max_n (local.get $i))))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $scan (i32.lt_u (local.get $i) (i32.const 100000))))
    (call $put_cstr (i32.const 6528))
    (call $put_int (local.get $max_len))
    (call $put_cstr (i32.const 6656))
    (call $put_int (local.get $max_n))
    (call $put_cstr (i32.const 6784)))

  ;; ---- the client ----
  (func (export "_start") (local $n i32) (local $l i32) (local $a i32) (local $k i32) (local $best i32) (local $best_len i32)
    (call $library_main)
    (local.set $n (i32.const 1))
    (loop $count
      (local.set $a (i32.add (i32.const 12288) (i32.shl (call $hailstone (local.get $n)) (i32.const 2))))
      (i32.store (local.get $a) (i32.add (i32.load (local.get $a)) (i32.const 1)))
      (local.set $n (i32.add (local.get $n) (i32.const 1)))
      (br_if $count (i32.lt_u (local.get $n) (i32.const 100000))))
    (loop $scan
      (local.set $l (i32.load (i32.add (i32.const 12288) (i32.shl (local.get $k) (i32.const 2)))))
      (if (i32.gt_u (local.get $l) (local.get $best))
        (then (local.set $best (local.get $l)) (local.set $best_len (local.get $k))))
      (local.set $k (i32.add (local.get $k) (i32.const 1)))
      (br_if $scan (i32.lt_u (local.get $k) (i32.const 1000))))
    (call $put_cstr (i32.const 6912))
    (call $put_int (local.get $best_len))
    (call $put_cstr (i32.const 7040))
    (call $put_int (local.get $best))
    (call $put_cstr (i32.const 7168))
    (call $flush)))
