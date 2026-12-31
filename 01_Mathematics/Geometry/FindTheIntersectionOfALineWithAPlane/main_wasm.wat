;; Rosetta Code: Find the intersection of a line with a plane - https://rosettacode.org/wiki/Find_the_intersection_of_a_line_with_a_plane
;; Transliterated from main_py.py (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; Vectors live in linear memory as three f64 each. The printer handles a whole result (sign, integer part, ".0"), which is all this task gives.
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7     iovec for fd_write      8..11  bytes-written result
  ;;   64..     constant strings        128..  vectors (24 bytes each): normal 128, plane point 152, direction 176, ray point 200, w 224, psi 248
  ;;   4096..   output buffer (flushed once at the end)
  (data (i32.const 64) "intersection at [")   ;; 64, 17 bytes
  (data (i32.const 96) ", ")                  ;; 96, 2 bytes
  (global $out (mut i32) (i32.const 4096))

  ;; ---- output helpers ----
  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  (func $puts (param $p i32) (param $len i32)
    (local $i i32)
    (loop $next
      (call $putc (i32.load8_u (i32.add (local.get $p) (local.get $i))))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $next (i32.lt_s (local.get $i) (local.get $len)))))

  (func $flush
    (i32.store (i32.const 0) (i32.const 4096))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 4096)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 4096)))

  ;; non-negative integer in decimal
  (func $put_int (param $n i64)
    (if (i64.ge_u (local.get $n) (i64.const 10))
      (then (call $put_int (i64.div_u (local.get $n) (i64.const 10)))))
    (call $putc (i32.add (i32.const 48) (i32.wrap_i64 (i64.rem_u (local.get $n) (i64.const 10))))))

  ;; a whole f64 as "-5.0" or "0.0" (a zero of either sign prints as 0.0)
  (func $put_f (param $x f64)
    (if (f64.lt (local.get $x) (f64.const 0))
      (then (call $putc (i32.const 45)) (local.set $x (f64.neg (local.get $x)))))
    (call $put_int (i64.trunc_f64_s (local.get $x)))
    (call $putc (i32.const 46))
    (call $putc (i32.const 48)))

  ;; ---- vector helpers: a vector is the address of three f64 ----
  (func $set (param $p i32) (param $x f64) (param $y f64) (param $z f64)
    (f64.store (local.get $p) (local.get $x))
    (f64.store offset=8 (local.get $p) (local.get $y))
    (f64.store offset=16 (local.get $p) (local.get $z)))

  (func $dot (param $a i32) (param $b i32) (result f64)
    (f64.add
      (f64.add
        (f64.mul (f64.load (local.get $a)) (f64.load (local.get $b)))
        (f64.mul (f64.load offset=8 (local.get $a)) (f64.load offset=8 (local.get $b))))
      (f64.mul (f64.load offset=16 (local.get $a)) (f64.load offset=16 (local.get $b)))))

  (func $main (export "_start")
    (local $ndotu f64) (local $si f64) (local $i i32) (local $o i32)
    ;; Define plane
    (call $set (i32.const 128) (f64.const 0) (f64.const 0) (f64.const 1))
    (call $set (i32.const 152) (f64.const 0) (f64.const 0) (f64.const 5))
    ;; Define ray
    (call $set (i32.const 176) (f64.const 0) (f64.const -1) (f64.const -1))
    (call $set (i32.const 200) (f64.const 0) (f64.const 0) (f64.const 10))

    (local.set $ndotu (call $dot (i32.const 128) (i32.const 176)))
    ;; |ndotu| < 1e-6: no intersection (not reached for this data)
    (if (f64.lt (f64.abs (local.get $ndotu)) (f64.const 1e-6))
      (then (return)))

    ;; w = rayPoint - planePoint
    (loop $wl
      (f64.store (i32.add (i32.const 224) (local.get $o))
        (f64.sub (f64.load (i32.add (i32.const 200) (local.get $o))) (f64.load (i32.add (i32.const 152) (local.get $o)))))
      (local.set $o (i32.add (local.get $o) (i32.const 8)))
      (br_if $wl (i32.lt_u (local.get $o) (i32.const 24))))
    ;; si = -(normal . w) / ndotu
    (local.set $si (f64.div (f64.neg (call $dot (i32.const 128) (i32.const 224))) (local.get $ndotu)))
    ;; psi = w + si * direction + planePoint
    (local.set $o (i32.const 0))
    (loop $pl
      (f64.store (i32.add (i32.const 248) (local.get $o))
        (f64.add
          (f64.add (f64.load (i32.add (i32.const 224) (local.get $o)))
                   (f64.mul (local.get $si) (f64.load (i32.add (i32.const 176) (local.get $o)))))
          (f64.load (i32.add (i32.const 152) (local.get $o)))))
      (local.set $o (i32.add (local.get $o) (i32.const 8)))
      (br_if $pl (i32.lt_u (local.get $o) (i32.const 24))))

    (call $puts (i32.const 64) (i32.const 17))
    (call $put_f (f64.load (i32.const 248)))
    (call $puts (i32.const 96) (i32.const 2))
    (call $put_f (f64.load (i32.const 256)))
    (call $puts (i32.const 96) (i32.const 2))
    (call $put_f (f64.load (i32.const 264)))
    (call $putc (i32.const 93))
    (call $putc (i32.const 10))
    (call $flush)))
