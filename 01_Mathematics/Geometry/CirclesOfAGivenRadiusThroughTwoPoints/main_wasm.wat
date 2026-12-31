;; Rosetta Code: Circles of given radius through two points - https://rosettacode.org/wiki/Circles_of_given_radius_through_two_points
;; Transliterated from main_py.py (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; Each value is rounded to 14 significant digits (D74, an exact tie to the even digit) by the printer $put_f64, which handles 0.1 <= |x| < 10 and zero,
;; and prints the shortest form with ".0" on a whole number; the radius is printed with six decimals by $put_fixed6. sqrt is the f64.sqrt instruction.
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7     iovec for fd_write      8..11  bytes-written result
  ;;   64..     constant strings        4096..   output buffer (flushed once at the end)
  (data (i32.const 64) "Through points:\0a  Pt(x=")  ;; S_THROUGH: 64, 23 bytes
  (data (i32.const 87) ", y=")  ;; S_Y: 87, 4 bytes
  (data (i32.const 91) "),\0a  Pt(x=")  ;; S_MID: 91, 10 bytes
  (data (i32.const 101) ")\0a  and radius ")  ;; S_RAD: 101, 15 bytes
  (data (i32.const 116) "\0aYou can construct the following circles:\0a")  ;; S_CAN: 116, 42 bytes
  (data (i32.const 158) "  Circle(x=")  ;; S_CIRC: 158, 11 bytes
  (data (i32.const 169) ", r=")  ;; S_R: 169, 4 bytes
  (data (i32.const 173) ")\0a")  ;; S_END: 173, 2 bytes
  (data (i32.const 175) "  ERROR: ")  ;; S_ERR: 175, 9 bytes
  (data (i32.const 184) "radius of zero")  ;; S_E1: 184, 14 bytes
  (data (i32.const 198) "coincident points gives infinite number of Circles")  ;; S_E2: 198, 50 bytes
  (data (i32.const 248) "separation of points > diameter")  ;; S_E3: 248, 31 bytes
  (data (i32.const 279) "\0a")  ;; S_NL: 279, 1 bytes
  (data (i32.const 280) "0.0")  ;; S_ZERO: 280, 3 bytes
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

  ;; ---- printing: zero as "0.0"; otherwise x (0.1 <= |x| < 10) rounded to 14 significant digits, an exact tie going to the even digit,
  ;; as "d.ddd" without trailing zeros, at least "d.0" ----
  (func $put_f64 (param $x f64)
    (local $v f64) (local $n f64) (local $d f64) (local $q i64) (local $len i32) (local $start i32) (local $i i32)
    (local $frac i64) (local $dec i32) (local $scale i64)
    (if (f64.eq (local.get $x) (f64.const 0))
      (then (call $puts (i32.const 280) (i32.const 3)) (return)))
    (if (f64.lt (local.get $x) (f64.const 0))
      (then (call $putc (i32.const 45)) (local.set $x (f64.neg (local.get $x)))))
    ;; 14 significant digits: 13 decimals when x >= 1, otherwise 14
    (if (f64.ge (local.get $x) (f64.const 1))
      (then (local.set $dec (i32.const 13)) (local.set $scale (i64.const 10000000000000)))
      (else (local.set $dec (i32.const 14)) (local.set $scale (i64.const 100000000000000))))
    (local.set $v (f64.mul (local.get $x) (f64.convert_i64_s (local.get $scale))))
    (local.set $n (f64.floor (local.get $v)))
    (local.set $d (f64.sub (local.get $v) (local.get $n)))
    (if (i32.or
          (f64.gt (local.get $d) (f64.const 0.5))
          (i32.and (f64.eq (local.get $d) (f64.const 0.5))
            (f64.eq (f64.sub (local.get $n) (f64.mul (f64.const 2) (f64.floor (f64.mul (local.get $n) (f64.const 0.5))))) (f64.const 1))))
      (then (local.set $n (f64.add (local.get $n) (f64.const 1)))))
    (local.set $q (i64.trunc_f64_s (local.get $n)))
    ;; integer part (one digit), then the decimals
    (call $putc (i32.add (i32.const 48) (i32.wrap_i64 (i64.div_u (local.get $q) (local.get $scale)))))
    (call $putc (i32.const 46))
    (local.set $frac (i64.rem_u (local.get $q) (local.get $scale)))
    ;; drop trailing zeros, keep at least one digit
    (local.set $len (local.get $dec))
    (loop $trim
      (if (i32.and (i32.gt_s (local.get $len) (i32.const 1))
                   (i64.eqz (i64.rem_u (local.get $frac) (i64.const 10))))
        (then
          (local.set $frac (i64.div_u (local.get $frac) (i64.const 10)))
          (local.set $len (i32.sub (local.get $len) (i32.const 1)))
          (br $trim))))
    (local.set $start (global.get $out))
    (global.set $out (i32.add (global.get $out) (local.get $len)))
    (local.set $i (i32.sub (local.get $len) (i32.const 1)))
    (loop $digits
      (i32.store8 (i32.add (local.get $start) (local.get $i))
        (i32.add (i32.const 48) (i32.wrap_i64 (i64.rem_u (local.get $frac) (i64.const 10)))))
      (local.set $frac (i64.div_u (local.get $frac) (i64.const 10)))
      (local.set $i (i32.sub (local.get $i) (i32.const 1)))
      (br_if $digits (i32.ge_s (local.get $i) (i32.const 0)))))

  ;; ---- a radius (0 <= r < 10) with six decimals, like "%f" ----
  (func $put_fixed6 (param $r f64)
    (local $n i64) (local $i i32) (local $start i32) (local $frac i64)
    (local.set $n (i64.trunc_f64_s (f64.add (f64.mul (local.get $r) (f64.const 1000000)) (f64.const 0.5))))
    (call $putc (i32.add (i32.const 48) (i32.wrap_i64 (i64.div_u (local.get $n) (i64.const 1000000)))))
    (call $putc (i32.const 46))
    (local.set $frac (i64.rem_u (local.get $n) (i64.const 1000000)))
    (local.set $start (global.get $out))
    (global.set $out (i32.add (global.get $out) (i32.const 6)))
    (local.set $i (i32.const 5))
    (loop $digits
      (i32.store8 (i32.add (local.get $start) (local.get $i))
        (i32.add (i32.const 48) (i32.wrap_i64 (i64.rem_u (local.get $frac) (i64.const 10)))))
      (local.set $frac (i64.div_u (local.get $frac) (i64.const 10)))
      (local.set $i (i32.sub (local.get $i) (i32.const 1)))
      (br_if $digits (i32.ge_s (local.get $i) (i32.const 0)))))

  ;; "Circle(x=..., y=..., r=...)" without the indent: S_CIRC holds the indent too
  (func $put_circle (param $x f64) (param $y f64) (param $r f64)
    (call $puts (i32.const 158) (i32.const 11))
    (call $put_f64 (local.get $x))
    (call $puts (i32.const 87) (i32.const 4))
    (call $put_f64 (local.get $y))
    (call $puts (i32.const 169) (i32.const 4))
    (call $put_f64 (local.get $r))
    (call $puts (i32.const 173) (i32.const 2)))

  ;; one test case, as circles_from_p1p2r and the print loop of main_py.py
  (func $run (param $x1 f64) (param $y1 f64) (param $x2 f64) (param $y2 f64) (param $r f64)
    (local $dx f64) (local $dy f64) (local $q f64) (local $x3 f64) (local $y3 f64) (local $d f64) (local $h f64) (local $ar f64)
    (call $puts (i32.const 64) (i32.const 23))
    (call $put_f64 (local.get $x1))
    (call $puts (i32.const 87) (i32.const 4))
    (call $put_f64 (local.get $y1))
    (call $puts (i32.const 91) (i32.const 10))
    (call $put_f64 (local.get $x2))
    (call $puts (i32.const 87) (i32.const 4))
    (call $put_f64 (local.get $y2))
    (call $puts (i32.const 101) (i32.const 15))
    (call $put_fixed6 (local.get $r))
    (call $puts (i32.const 116) (i32.const 42))
    ;; radius of zero
    (if (f64.eq (local.get $r) (f64.const 0))
      (then
        (call $puts (i32.const 175) (i32.const 9)) (call $puts (i32.const 184) (i32.const 14))
        (call $puts (i32.const 279) (i32.const 1)) (call $puts (i32.const 279) (i32.const 1))
        (return)))
    ;; coincident points
    (if (i32.and (f64.eq (local.get $x1) (local.get $x2)) (f64.eq (local.get $y1) (local.get $y2)))
      (then
        (call $puts (i32.const 175) (i32.const 9)) (call $puts (i32.const 198) (i32.const 50))
        (call $puts (i32.const 279) (i32.const 1)) (call $puts (i32.const 279) (i32.const 1))
        (return)))
    (local.set $dx (f64.sub (local.get $x2) (local.get $x1)))
    (local.set $dy (f64.sub (local.get $y2) (local.get $y1)))
    (local.set $q (f64.sqrt (f64.add (f64.mul (local.get $dx) (local.get $dx)) (f64.mul (local.get $dy) (local.get $dy)))))
    ;; separation of points > diameter
    (if (f64.gt (local.get $q) (f64.mul (f64.const 2) (local.get $r)))
      (then
        (call $puts (i32.const 175) (i32.const 9)) (call $puts (i32.const 248) (i32.const 31))
        (call $puts (i32.const 279) (i32.const 1)) (call $puts (i32.const 279) (i32.const 1))
        (return)))
    (local.set $x3 (f64.div (f64.add (local.get $x1) (local.get $x2)) (f64.const 2)))
    (local.set $y3 (f64.div (f64.add (local.get $y1) (local.get $y2)) (f64.const 2)))
    (local.set $h (f64.div (local.get $q) (f64.const 2)))
    (local.set $d (f64.sqrt (f64.sub (f64.mul (local.get $r) (local.get $r)) (f64.mul (local.get $h) (local.get $h)))))
    (local.set $ar (f64.abs (local.get $r)))
    (call $put_circle
      (f64.sub (local.get $x3) (f64.div (f64.mul (local.get $d) (local.get $dy)) (local.get $q)))
      (f64.add (local.get $y3) (f64.div (f64.mul (local.get $d) (local.get $dx)) (local.get $q)))
      (local.get $ar))
    (call $put_circle
      (f64.add (local.get $x3) (f64.div (f64.mul (local.get $d) (local.get $dy)) (local.get $q)))
      (f64.sub (local.get $y3) (f64.div (f64.mul (local.get $d) (local.get $dx)) (local.get $q)))
      (local.get $ar))
    (call $puts (i32.const 279) (i32.const 1)))

  (func (export "_start")
    (call $run (f64.const 0.1234) (f64.const 0.9876) (f64.const 0.8765) (f64.const 0.2345) (f64.const 2.0))
    (call $run (f64.const 0.0) (f64.const 2.0) (f64.const 0.0) (f64.const 0.0) (f64.const 1.0))
    (call $run (f64.const 0.1234) (f64.const 0.9876) (f64.const 0.1234) (f64.const 0.9876) (f64.const 2.0))
    (call $run (f64.const 0.1234) (f64.const 0.9876) (f64.const 0.8765) (f64.const 0.2345) (f64.const 0.5))
    (call $run (f64.const 0.1234) (f64.const 0.9876) (f64.const 0.1234) (f64.const 0.9876) (f64.const 0.0))
    (call $flush)))
