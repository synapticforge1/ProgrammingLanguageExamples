;; Original example from this collection (not a Rosetta Code task): Bucket sort
;; Transliterated from main_py.py.
;; WebAssembly has no "%.2f" formatter: $put_f2 rounds the value to whole hundredths (f64.nearest) and places the point.
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7 iovec for fd_write   8..11 bytes-written result   32..63 digit scratch (filled from the end)
  ;;   64..93 text   128..175 the first list   192..271 the second list
  ;;   512.. the sorted list   1024.. output buffer (flushed once at the end)
  ;;   4096.. the number of values in each bucket (i32)
  ;;   8192.. the buckets: n rows with room for n f64 values each
  (global $out (mut i32) (i32.const 1024))
  (global $sorted i32 (i32.const 512))
  (global $counts i32 (i32.const 4096))
  (global $buckets i32 (i32.const 8192))

  (data (i32.const 64) "ORIGINAL LIST:\n")
  (data (i32.const 80) "SORTED LIST:\n")
  ;; 1.20, 0.22, 0.43, 0.36, 0.39, 0.27  as little-endian f64 values
  (data (i32.const 128)
    "\33\33\33\33\33\33\f3\3f" "\29\5c\8f\c2\f5\28\cc\3f" "\85\eb\51\b8\1e\85\db\3f"
    "\0a\d7\a3\70\3d\0a\d7\3f" "\f6\28\5c\8f\c2\f5\d8\3f" "\48\e1\7a\14\ae\47\d1\3f")
  ;; 29, 3, 11.5, 7, 3, 50, 18.25, 25, 0, 7
  (data (i32.const 192)
    "\00\00\00\00\00\00\3d\40" "\00\00\00\00\00\00\08\40" "\00\00\00\00\00\00\27\40"
    "\00\00\00\00\00\00\1c\40" "\00\00\00\00\00\00\08\40" "\00\00\00\00\00\00\49\40"
    "\00\00\00\00\00\40\32\40" "\00\00\00\00\00\00\39\40" "\00\00\00\00\00\00\00\00"
    "\00\00\00\00\00\00\1c\40")

  ;; ---- output helpers ----
  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  (func $put_str (param $p i32) (param $len i32)
    (local $end i32)
    (local.set $end (i32.add (local.get $p) (local.get $len)))
    (loop $next
      (call $putc (i32.load8_u (local.get $p)))
      (local.set $p (i32.add (local.get $p) (i32.const 1)))
      (br_if $next (i32.lt_u (local.get $p) (local.get $end)))))

  (func $flush
    (i32.store (i32.const 0) (i32.const 1024))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 1024)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 1024)))

  ;; store one character in front of the text that starts at p; returns the new start
  (func $prepend (param $p i32) (param $c i32) (result i32)
    (i32.store8 (i32.sub (local.get $p) (i32.const 1)) (local.get $c))
    (i32.sub (local.get $p) (i32.const 1)))

  ;; "%.2f" (0 <= x < 1e15)
  (func $put_f2 (param $x f64)
    (local $n i64) (local $p i32) (local $digits i32)
    (local.set $n (i64.trunc_f64_s (f64.nearest (f64.mul (local.get $x) (f64.const 100)))))
    (local.set $p (i32.const 64))
    ;; digits from the right, the point after two of them, at least one digit before the point
    (loop $d
      (local.set $p (call $prepend (local.get $p)
        (i32.add (i32.const 48) (i32.wrap_i64 (i64.rem_u (local.get $n) (i64.const 10))))))
      (local.set $n (i64.div_u (local.get $n) (i64.const 10)))
      (local.set $digits (i32.add (local.get $digits) (i32.const 1)))
      (if (i32.eq (local.get $digits) (i32.const 2))
        (then (local.set $p (call $prepend (local.get $p) (i32.const 46))))) ;; '.'
      (br_if $d (i32.or (i32.lt_s (local.get $digits) (i32.const 3)) (i64.ne (local.get $n) (i64.const 0)))))
    (call $put_str (local.get $p) (i32.sub (i32.const 64) (local.get $p))))

  ;; the address of element i of the f64 array at a, and its value
  (func $at (param $a i32) (param $i i32) (result i32)
    (i32.add (local.get $a) (i32.shl (local.get $i) (i32.const 3))))
  (func $get (param $a i32) (param $i i32) (result f64)
    (f64.load (call $at (local.get $a) (local.get $i))))

  ;; print the n numbers at a as "[1.20, 0.22]"
  (func $show (param $a i32) (param $n i32)
    (local $i i32)
    (call $putc (i32.const 91)) ;; '['
    (loop $next
      (if (local.get $i)
        (then (call $putc (i32.const 44)) (call $putc (i32.const 32)))) ;; ", "
      (call $put_f2 (call $get (local.get $a) (local.get $i)))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $next (i32.lt_s (local.get $i) (local.get $n))))
    (call $putc (i32.const 93)) ;; ']'
    (call $putc (i32.const 10)))

  ;; ---- bucket sort ----
  ;; the address of bucket j (a row of n values), and of its count
  (func $bucket (param $j i32) (param $n i32) (result i32)
    (call $at (global.get $buckets) (i32.mul (local.get $j) (local.get $n))))
  (func $count (param $j i32) (result i32)
    (i32.add (global.get $counts) (i32.shl (local.get $j) (i32.const 2))))

  (func $insertion_sort (param $a i32) (param $n i32)
    (local $i i32) (local $j i32) (local $value f64)
    (local.set $i (i32.const 1))
    (block $done (loop $next
      (br_if $done (i32.ge_s (local.get $i) (local.get $n)))
      (local.set $value (call $get (local.get $a) (local.get $i)))
      (local.set $j (i32.sub (local.get $i) (i32.const 1)))
      (block $placed (loop $shift
        (br_if $placed (i32.lt_s (local.get $j) (i32.const 0)))
        (br_if $placed (f64.ge (local.get $value) (call $get (local.get $a) (local.get $j))))
        (f64.store offset=8 (call $at (local.get $a) (local.get $j)) (call $get (local.get $a) (local.get $j)))
        (local.set $j (i32.sub (local.get $j) (i32.const 1)))
        (br $shift)))
      (f64.store offset=8 (call $at (local.get $a) (local.get $j)) (local.get $value))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br $next))))

  ;; sort the n numbers at a into $sorted
  (func $bucket_sort (param $a i32) (param $n i32)
    (local $i i32) (local $j i32) (local $c i32) (local $k i32) (local $max f64) (local $size f64)
    ;; Find the maximum value; it and the length of the list decide which value goes into which bucket
    (local.set $max (f64.load (local.get $a)))
    (loop $next
      (local.set $max (f64.max (local.get $max) (call $get (local.get $a) (local.get $i))))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $next (i32.lt_s (local.get $i) (local.get $n))))
    (local.set $size (f64.div (local.get $max) (f64.convert_i32_s (local.get $n))))

    ;; Empty the n buckets
    (memory.fill (global.get $counts) (i32.const 0) (i32.shl (local.get $n) (i32.const 2)))

    ;; Put the values into the buckets based on the size
    (local.set $i (i32.const 0))
    (loop $next
      (local.set $j (i32.trunc_f64_s (f64.div (call $get (local.get $a) (local.get $i)) (local.get $size))))
      (if (i32.eq (local.get $j) (local.get $n))
        (then (local.set $j (i32.sub (local.get $n) (i32.const 1)))))
      (local.set $c (i32.load (call $count (local.get $j))))
      (f64.store (call $at (call $bucket (local.get $j) (local.get $n)) (local.get $c))
        (call $get (local.get $a) (local.get $i)))
      (i32.store (call $count (local.get $j)) (i32.add (local.get $c) (i32.const 1)))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $next (i32.lt_s (local.get $i) (local.get $n))))

    ;; Sort the values within each bucket
    (local.set $j (i32.const 0))
    (loop $next
      (call $insertion_sort (call $bucket (local.get $j) (local.get $n)) (i32.load (call $count (local.get $j))))
      (local.set $j (i32.add (local.get $j) (i32.const 1)))
      (br_if $next (i32.lt_s (local.get $j) (local.get $n))))

    ;; Join the sorted buckets into a single list
    (local.set $j (i32.const 0))
    (loop $next
      (local.set $c (i32.load (call $count (local.get $j))))
      (memory.copy (call $at (global.get $sorted) (local.get $k)) (call $bucket (local.get $j) (local.get $n))
        (i32.shl (local.get $c) (i32.const 3)))
      (local.set $k (i32.add (local.get $k) (local.get $c)))
      (local.set $j (i32.add (local.get $j) (i32.const 1)))
      (br_if $next (i32.lt_s (local.get $j) (local.get $n)))))

  (func $run (param $a i32) (param $n i32)
    (call $put_str (i32.const 64) (i32.const 15)) ;; "ORIGINAL LIST:"
    (call $show (local.get $a) (local.get $n))
    (call $put_str (i32.const 80) (i32.const 13)) ;; "SORTED LIST:"
    (call $bucket_sort (local.get $a) (local.get $n))
    (call $show (global.get $sorted) (local.get $n)))

  ;; The numbers must be 0 or more, with at least one above 0
  (func (export "_start")
    (call $run (i32.const 128) (i32.const 6))
    (call $run (i32.const 192) (i32.const 10))
    (call $flush)))
