;; Rosetta Code: Angles (geometric), normalization and conversion - https://rosettacode.org/wiki/Angles_(geometric),_normalization_and_conversion
;; Transliterated from main_py.py (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI for output. Normalization and conversion are picked by unit number
;; (0 degrees, 1 gradians, 2 mils, 3 radians); the printer writes each value as Python's repr(round(x, 4)), see $fmt.
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7     iovec for fd_write      8..11  bytes-written result
  ;;   16..63   scratch for digits      2048..2143  the twelve angles (f64)
  ;;   3000..   padded texts (see the data segments)     4096..  output buffer (flushed once at the end)
  (global $out (mut i32) (i32.const 4096))
  (global $pi f64 (f64.const 3.141592653589793))

  ;; "Angle", "Normalized", "Unit", "Degrees", "Gradians", "Mils" padded to 16 columns, then "Radians\n"
  (data (i32.const 3000) "Angle           Normalized      Unit            Degrees         Gradians        Mils            Radians\0a")
  ;; the four unit names padded to 16 columns, at 3200 + 16 * unit
  (data (i32.const 3200) "Degrees         Gradians        Mils            Radians         ")

  ;; ---- output helpers ----
  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  (func $put_str (param $p i32) (param $n i32) (local $i i32)
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $i) (local.get $n)))
        (call $putc (i32.load8_u (i32.add (local.get $p) (local.get $i))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next))))

  (func $put_i64 (param $v i64) (local $p i32)
    (local.set $p (i32.const 64))
    (loop $digits
      (local.set $p (i32.sub (local.get $p) (i32.const 1)))
      (i32.store8 (local.get $p)
        (i32.add (i32.const 48) (i32.wrap_i64 (i64.rem_u (local.get $v) (i64.const 10)))))
      (local.set $v (i64.div_u (local.get $v) (i64.const 10)))
      (br_if $digits (i64.ne (local.get $v) (i64.const 0))))
    (call $put_str (local.get $p) (i32.sub (i32.const 64) (local.get $p))))

  (func $flush
    (i32.store (i32.const 0) (i32.const 4096))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 4096)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 4096)))

  ;; ---- the angles ----
  (func $normalize (param $angle f64) (param $n f64) (result f64) (local $a f64)
    (local.set $a (local.get $angle))
    (block $d1
      (loop $l1
        (br_if $d1 (f64.gt (local.get $a) (f64.neg (local.get $n))))
        (local.set $a (f64.add (local.get $a) (local.get $n)))
        (br $l1)))
    (block $d2
      (loop $l2
        (br_if $d2 (f64.lt (local.get $a) (local.get $n)))
        (local.set $a (f64.sub (local.get $a) (local.get $n)))
        (br $l2)))
    (local.get $a))

  (func $normal (param $unit i32) (param $a f64) (result f64)
    (if (i32.eq (local.get $unit) (i32.const 0)) (then (return (call $normalize (local.get $a) (f64.const 360)))))
    (if (i32.eq (local.get $unit) (i32.const 1)) (then (return (call $normalize (local.get $a) (f64.const 400)))))
    (if (i32.eq (local.get $unit) (i32.const 2)) (then (return (call $normalize (local.get $a) (f64.const 6400)))))
    (call $normalize (local.get $a) (f64.mul (f64.const 2) (global.get $pi))))

  ;; conversion from unit $src to unit $dst, the same formulas as main_py.py
  (func $convert (param $src i32) (param $dst i32) (param $a f64) (result f64) (local $k i32)
    (local.set $k (i32.add (i32.mul (local.get $src) (i32.const 4)) (local.get $dst)))
    (if (i32.eq (local.get $k) (i32.const 1)) (then (return (f64.div (f64.mul (local.get $a) (f64.const 10)) (f64.const 9)))))
    (if (i32.eq (local.get $k) (i32.const 2)) (then (return (f64.div (f64.mul (local.get $a) (f64.const 160)) (f64.const 9)))))
    (if (i32.eq (local.get $k) (i32.const 3)) (then (return (f64.div (f64.mul (local.get $a) (global.get $pi)) (f64.const 180)))))
    (if (i32.eq (local.get $k) (i32.const 4)) (then (return (f64.div (f64.mul (local.get $a) (f64.const 9)) (f64.const 10)))))
    (if (i32.eq (local.get $k) (i32.const 6)) (then (return (f64.mul (local.get $a) (f64.const 16)))))
    (if (i32.eq (local.get $k) (i32.const 7)) (then (return (f64.div (f64.mul (local.get $a) (global.get $pi)) (f64.const 200)))))
    (if (i32.eq (local.get $k) (i32.const 8)) (then (return (f64.div (f64.mul (local.get $a) (f64.const 9)) (f64.const 160)))))
    (if (i32.eq (local.get $k) (i32.const 9)) (then (return (f64.div (local.get $a) (f64.const 16)))))
    (if (i32.eq (local.get $k) (i32.const 11)) (then (return (f64.div (f64.mul (local.get $a) (global.get $pi)) (f64.const 3200)))))
    (if (i32.eq (local.get $k) (i32.const 12)) (then (return (f64.div (f64.mul (local.get $a) (f64.const 180)) (global.get $pi)))))
    (if (i32.eq (local.get $k) (i32.const 13)) (then (return (f64.div (f64.mul (local.get $a) (f64.const 200)) (global.get $pi)))))
    (if (i32.eq (local.get $k) (i32.const 14)) (then (return (f64.div (f64.mul (local.get $a) (f64.const 3200)) (global.get $pi)))))
    (local.get $a))

  ;; Python's repr(round(x, 4)): x * 10000 is rounded half to even on its exact value. The product p = x * 10000 is a
  ;; double, its exact error e comes from Dekker's two-product (no fma needed).
  (func $fmt (param $x f64)
    (local $a f64) (local $p f64) (local $c f64) (local $ah f64) (local $al f64) (local $e f64) (local $t f64)
    (local $n i64) (local $f i32) (local $len i32)
    (if (f64.lt (local.get $x) (f64.const 0)) (then (call $putc (i32.const 45))))
    (local.set $a (f64.abs (local.get $x)))
    (local.set $p (f64.mul (local.get $a) (f64.const 10000)))
    (local.set $c (f64.mul (f64.const 134217729) (local.get $a)))
    (local.set $ah (f64.sub (local.get $c) (f64.sub (local.get $c) (local.get $a))))
    (local.set $al (f64.sub (local.get $a) (local.get $ah)))
    (local.set $e (f64.add (f64.sub (f64.mul (local.get $ah) (f64.const 10000)) (local.get $p))
                           (f64.mul (local.get $al) (f64.const 10000))))
    (local.set $n (i64.trunc_f64_s (local.get $p)))
    (local.set $t (f64.sub (f64.sub (local.get $p) (f64.convert_i64_s (local.get $n))) (f64.const 0.5)))
    (if (i32.or (f64.gt (local.get $t) (f64.const 0))
                (i32.and (f64.eq (local.get $t) (f64.const 0)) (f64.gt (local.get $e) (f64.const 0))))
      (then (local.set $n (i64.add (local.get $n) (i64.const 1))))
      (else
        (if (i32.and (i32.and (f64.eq (local.get $t) (f64.const 0)) (f64.eq (local.get $e) (f64.const 0)))
                     (i64.eq (i64.rem_u (local.get $n) (i64.const 2)) (i64.const 1)))
          (then (local.set $n (i64.add (local.get $n) (i64.const 1)))))))
    (call $put_i64 (i64.div_u (local.get $n) (i64.const 10000)))
    (call $putc (i32.const 46))
    (local.set $f (i32.wrap_i64 (i64.rem_u (local.get $n) (i64.const 10000))))
    (i32.store8 (i32.const 16) (i32.add (i32.const 48) (i32.div_u (local.get $f) (i32.const 1000))))
    (i32.store8 (i32.const 17) (i32.add (i32.const 48) (i32.rem_u (i32.div_u (local.get $f) (i32.const 100)) (i32.const 10))))
    (i32.store8 (i32.const 18) (i32.add (i32.const 48) (i32.rem_u (i32.div_u (local.get $f) (i32.const 10)) (i32.const 10))))
    (i32.store8 (i32.const 19) (i32.add (i32.const 48) (i32.rem_u (local.get $f) (i32.const 10))))
    (local.set $len (i32.const 4))
    (block $done
      (loop $trim
        (br_if $done (i32.le_u (local.get $len) (i32.const 1)))
        (br_if $done (i32.ne (i32.load8_u (i32.add (i32.const 15) (local.get $len))) (i32.const 48)))
        (local.set $len (i32.sub (local.get $len) (i32.const 1)))
        (br $trim)))
    (call $put_str (i32.const 16) (local.get $len)))

  ;; a value followed by spaces up to the 16-column width
  (func $cell (param $x f64) (local $start i32)
    (local.set $start (global.get $out))
    (call $fmt (local.get $x))
    (block $done
      (loop $pad
        (br_if $done (i32.ge_u (i32.sub (global.get $out) (local.get $start)) (i32.const 16)))
        (call $putc (i32.const 32))
        (br $pad))))

  (func $main (export "_start")
    (local $k i32) (local $i i32) (local $j i32) (local $angle f64) (local $n f64)
    (f64.store (i32.const 2048) (f64.const -2))
    (f64.store (i32.const 2056) (f64.const -1))
    (f64.store (i32.const 2064) (f64.const 0))
    (f64.store (i32.const 2072) (f64.const 1))
    (f64.store (i32.const 2080) (f64.const 2))
    (f64.store (i32.const 2088) (f64.const 6.2831853))
    (f64.store (i32.const 2096) (f64.const 16))
    (f64.store (i32.const 2104) (f64.const 57.2957795))
    (f64.store (i32.const 2112) (f64.const 359))
    (f64.store (i32.const 2120) (f64.const 399))
    (f64.store (i32.const 2128) (f64.const 6399))
    (f64.store (i32.const 2136) (f64.const 1000000))
    (call $put_str (i32.const 3000) (i32.const 104))
    (block $kdone
      (loop $kloop
        (br_if $kdone (i32.ge_u (local.get $k) (i32.const 12)))
        (local.set $angle (f64.load (i32.add (i32.const 2048) (i32.mul (local.get $k) (i32.const 8)))))
        (local.set $i (i32.const 0))
        (block $idone
          (loop $iloop
            (br_if $idone (i32.ge_u (local.get $i) (i32.const 4)))
            (local.set $n (call $normal (local.get $i) (local.get $angle)))
            (call $cell (local.get $angle))
            (call $cell (local.get $n))
            (call $put_str (i32.add (i32.const 3200) (i32.mul (local.get $i) (i32.const 16))) (i32.const 16))
            (local.set $j (i32.const 0))
            (block $jdone
              (loop $jloop
                (br_if $jdone (i32.ge_u (local.get $j) (i32.const 4)))
                (if (i32.lt_u (local.get $j) (i32.const 3))
                  (then (call $cell (call $convert (local.get $i) (local.get $j) (local.get $n))))
                  (else (call $fmt (call $convert (local.get $i) (local.get $j) (local.get $n)))))
                (local.set $j (i32.add (local.get $j) (i32.const 1)))
                (br $jloop)))
            (call $putc (i32.const 10))
            (local.set $i (i32.add (local.get $i) (i32.const 1)))
            (br $iloop)))
        (local.set $k (i32.add (local.get $k) (i32.const 1)))
        (br $kloop)))
    (call $flush))
)
