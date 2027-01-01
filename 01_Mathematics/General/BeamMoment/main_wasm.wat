;; Original example from this collection (not a Rosetta Code task): Beam moment
;; Transliterated from main_py.py.
;; The largest bending moment of a simply supported beam of length l under an even load w: w * l * l / 8.
;; WebAssembly has no "%.6f" formatter: $put_f6 rounds the value to whole millionths (f64.nearest) and places the point.
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7 iovec for fd_write   8..11 bytes-written result   32..63 digit scratch (filled from the end)
  ;;   64..127 the beams (w, l)   128.. text   1024.. output buffer (flushed once at the end)
  (global $out (mut i32) (i32.const 1024))

  ;; four beams as little-endian f64 pairs (w, l)
  (data (i32.const 64)
    "\00\00\00\00\00\00\59\40" "\00\00\00\00\00\00\24\40"  ;; 100.0, 10.0
    "\00\00\00\00\00\00\34\40" "\00\00\00\00\00\00\18\40"  ;; 20.0, 6.0
    "\00\00\00\00\00\00\29\40" "\00\00\00\00\00\00\10\40"  ;; 12.5, 4.0
    "\00\00\00\00\00\00\f8\3f" "\00\00\00\00\00\00\e0\3f") ;; 1.5, 0.5

  (data (i32.const 128) "w = ")
  (data (i32.const 132) ", l = ")
  (data (i32.const 138) ": moment = ")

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

  ;; "%.6f" (0 <= x < 1e12)
  (func $put_f6 (param $x f64)
    (local $n i64) (local $p i32) (local $digits i32)
    (local.set $n (i64.trunc_f64_s (f64.nearest (f64.mul (local.get $x) (f64.const 1000000)))))
    (local.set $p (i32.const 64))
    ;; digits from the right, the point after six of them, at least one digit before the point
    (loop $d
      (local.set $p (call $prepend (local.get $p)
        (i32.add (i32.const 48) (i32.wrap_i64 (i64.rem_u (local.get $n) (i64.const 10))))))
      (local.set $n (i64.div_u (local.get $n) (i64.const 10)))
      (local.set $digits (i32.add (local.get $digits) (i32.const 1)))
      (if (i32.eq (local.get $digits) (i32.const 6))
        (then (local.set $p (call $prepend (local.get $p) (i32.const 46))))) ;; '.'
      (br_if $d (i32.or (i32.lt_s (local.get $digits) (i32.const 7)) (i64.ne (local.get $n) (i64.const 0)))))
    (call $put_str (local.get $p) (i32.sub (i32.const 64) (local.get $p))))

  (func $mom (param $w f64) (param $l f64) (result f64)
    (f64.div (f64.mul (f64.mul (local.get $w) (local.get $l)) (local.get $l)) (f64.const 8)))

  (func (export "_start")
    (local $beam i32) (local $w f64) (local $l f64)
    (local.set $beam (i32.const 64))
    (loop $next
      (local.set $w (f64.load (local.get $beam)))
      (local.set $l (f64.load offset=8 (local.get $beam)))
      (call $put_str (i32.const 128) (i32.const 4))   ;; "w = "
      (call $put_f6 (local.get $w))
      (call $put_str (i32.const 132) (i32.const 6))   ;; ", l = "
      (call $put_f6 (local.get $l))
      (call $put_str (i32.const 138) (i32.const 11))  ;; ": moment = "
      (call $put_f6 (call $mom (local.get $w) (local.get $l)))
      (call $putc (i32.const 10))
      (local.set $beam (i32.add (local.get $beam) (i32.const 16)))
      (br_if $next (i32.lt_u (local.get $beam) (i32.const 128))))
    (call $flush)))
