;; Rosetta Code: Angle difference between two bearings - https://rosettacode.org/wiki/Angle_difference_between_two_bearings
;; Transliterated from main_py.py (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly has no fmod, so r = d - 360 * trunc(d / 360) is used (exact: the quotient is a small integer), then folded into -180 <= r < 180.
;; Printing to 11 decimals is done exactly, as printf does: the fraction is scaled by 2 until it is an integer m / 2^k, and the digits come from integer arithmetic on m.
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout: 0..7 iovec, 8..11 bytes written, 16..63 scratch, 1024.. the 12 pairs of f64, 4096.. output buffer
  (global $out (mut i32) (i32.const 4096))

  ;; b1, b2 pairs as little-endian f64 values
  (data (i32.const 1024)
    ;; 20, 45
    "\00\00\00\00\00\00\34\40" "\00\00\00\00\00\80\46\40"
    ;; -45, 45
    "\00\00\00\00\00\80\46\c0" "\00\00\00\00\00\80\46\40"
    ;; -85, 90
    "\00\00\00\00\00\40\55\c0" "\00\00\00\00\00\80\56\40"
    ;; -95, 90
    "\00\00\00\00\00\c0\57\c0" "\00\00\00\00\00\80\56\40"
    ;; -45, 125
    "\00\00\00\00\00\80\46\c0" "\00\00\00\00\00\40\5f\40"
    ;; -45, 145
    "\00\00\00\00\00\80\46\c0" "\00\00\00\00\00\20\62\40"
    ;; 29.4803, -88.6381
    "\d0\44\d8\f0\f4\7a\3d\40" "\f7\e4\61\a1\d6\28\56\c0"
    ;; -78.3251, -159.036
    "\7f\fb\3a\70\ce\94\53\c0" "\fe\d4\78\e9\26\e1\63\c0"
    ;; -70099.74233810938, 29840.67437876723
    "\e6\ec\9d\e0\3b\1d\f1\c0" "\98\8f\05\29\2b\24\dd\40"
    ;; -165313.6666297357, 33693.9894517456
    "\8b\f8\41\55\0d\2e\04\c1" "\0a\b5\96\a9\bf\73\e0\40"
    ;; 1174.8380510598456, -154146.66490124757
    "\a9\99\0e\2a\5a\5b\92\40" "\cb\be\b7\51\15\d1\02\c1"
    ;; 60175.77306795546, 42213.07192354373
    "\49\02\f9\bc\f8\61\ed\40" "\84\9a\32\4d\a2\9c\e4\40")
  (data (i32.const 2048) ".-------- b1 --------.-------- b2 --------.-------- db --------.\0a")

  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  (func $flush
    (i32.store (i32.const 0) (i32.const 4096))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 4096)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 4096)))

  (func $put_str (param $p i32) (param $n i32) (local $i i32)
    (loop $l
      (call $putc (i32.load8_u (i32.add (local.get $p) (local.get $i))))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $l (i32.lt_u (local.get $i) (local.get $n)))))

  ;; d - 360 * trunc(d / 360), folded into -180 <= r < 180
  (func $delta (param $b1 f64) (param $b2 f64) (result f64) (local $d f64) (local $r f64)
    (local.set $d (f64.sub (local.get $b2) (local.get $b1)))
    (local.set $r (f64.sub (local.get $d)
      (f64.mul (f64.trunc (f64.div (local.get $d) (f64.const 360))) (f64.const 360))))
    (if (f64.lt (local.get $r) (f64.const -180))
      (then (local.set $r (f64.add (local.get $r) (f64.const 360)))))
    (if (f64.ge (local.get $r) (f64.const 180))
      (then (local.set $r (f64.sub (local.get $r) (f64.const 360)))))
    (local.get $r))

  ;; x with 11 decimals (correctly rounded, ties to even), right-aligned in 19 columns
  (func $put_fixed (param $x f64)
    (local $neg i32) (local $a f64) (local $fl f64) (local $frac f64) (local $k i64) (local $m i64)
    (local $ip i64) (local $fd i64) (local $i i32) (local $half i64) (local $len i32) (local $t i64) (local $div i64)
    (local.set $neg (f64.lt (local.get $x) (f64.const 0)))
    (local.set $a (f64.abs (local.get $x)))
    (local.set $fl (f64.floor (local.get $a)))
    (local.set $frac (f64.sub (local.get $a) (local.get $fl)))
    (local.set $ip (i64.trunc_f64_u (local.get $fl)))
    (block $done
      (loop $scale
        (br_if $done (f64.eq (local.get $frac) (f64.floor (local.get $frac))))
        (local.set $frac (f64.mul (local.get $frac) (f64.const 2)))
        (local.set $k (i64.add (local.get $k) (i64.const 1)))
        (br $scale)))
    (local.set $m (i64.trunc_f64_u (local.get $frac)))
    (loop $dig
      (local.set $m (i64.mul (local.get $m) (i64.const 10)))
      (local.set $fd (i64.add (i64.mul (local.get $fd) (i64.const 10)) (i64.shr_u (local.get $m) (local.get $k))))
      (local.set $m (i64.and (local.get $m) (i64.sub (i64.shl (i64.const 1) (local.get $k)) (i64.const 1))))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $dig (i32.lt_u (local.get $i) (i32.const 11))))
    (if (i64.gt_u (local.get $k) (i64.const 0))
      (then
        (local.set $half (i64.shl (i64.const 1) (i64.sub (local.get $k) (i64.const 1))))
        (if (i32.or (i64.gt_u (local.get $m) (local.get $half))
              (i32.and (i64.eq (local.get $m) (local.get $half))
                       (i32.wrap_i64 (i64.and (local.get $fd) (i64.const 1)))))
          (then
            (local.set $fd (i64.add (local.get $fd) (i64.const 1)))
            (if (i64.eq (local.get $fd) (i64.const 100000000000))
              (then (local.set $fd (i64.const 0))
                    (local.set $ip (i64.add (local.get $ip) (i64.const 1)))))))))
    ;; length = sign + digits of ip + point + 11 decimals
    (local.set $len (i32.add (local.get $neg) (i32.const 12)))
    (local.set $t (local.get $ip))
    (loop $cnt
      (local.set $len (i32.add (local.get $len) (i32.const 1)))
      (local.set $t (i64.div_u (local.get $t) (i64.const 10)))
      (br_if $cnt (i64.ne (local.get $t) (i64.const 0))))
    (local.set $i (local.get $len))
    (block $padded
      (loop $pad
        (br_if $padded (i32.ge_u (local.get $i) (i32.const 19)))
        (call $putc (i32.const 32))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $pad)))
    (if (local.get $neg) (then (call $putc (i32.const 45))))
    ;; integer part: find the largest power of ten <= ip, then emit digits
    (local.set $div (i64.const 1))
    (block $found
      (loop $up
        (br_if $found (i64.lt_u (local.get $ip) (i64.mul (local.get $div) (i64.const 10))))
        (local.set $div (i64.mul (local.get $div) (i64.const 10)))
        (br $up)))
    (loop $emit
      (call $putc (i32.add (i32.const 48) (i32.wrap_i64 (i64.rem_u (i64.div_u (local.get $ip) (local.get $div)) (i64.const 10)))))
      (local.set $div (i64.div_u (local.get $div) (i64.const 10)))
      (br_if $emit (i64.ne (local.get $div) (i64.const 0))))
    (call $putc (i32.const 46))
    (local.set $div (i64.const 10000000000))
    (loop $frac_digits
      (call $putc (i32.add (i32.const 48) (i32.wrap_i64 (i64.rem_u (i64.div_u (local.get $fd) (local.get $div)) (i64.const 10)))))
      (local.set $div (i64.div_u (local.get $div) (i64.const 10)))
      (br_if $frac_digits (i64.ne (local.get $div) (i64.const 0)))))

  (func $main (export "_start") (local $i i32) (local $b1 f64) (local $b2 f64)
    (call $put_str (i32.const 2048) (i32.const 65))
    (loop $row
      (local.set $b1 (f64.load (i32.add (i32.const 1024) (i32.shl (local.get $i) (i32.const 4)))))
      (local.set $b2 (f64.load (i32.add (i32.const 1032) (i32.shl (local.get $i) (i32.const 4)))))
      (call $putc (i32.const 124)) (call $putc (i32.const 32))
      (call $put_fixed (local.get $b1))
      (call $putc (i32.const 124)) (call $putc (i32.const 32))
      (call $put_fixed (local.get $b2))
      (call $putc (i32.const 124)) (call $putc (i32.const 32))
      (call $put_fixed (call $delta (local.get $b1) (local.get $b2)))
      (call $putc (i32.const 124)) (call $putc (i32.const 10))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $row (i32.lt_u (local.get $i) (i32.const 12))))
    (call $flush))
)
