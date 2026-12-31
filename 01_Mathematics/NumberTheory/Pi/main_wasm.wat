;; Rosetta Code: Pi - https://rosettacode.org/wiki/Pi
;; Transliterated from main_py.py (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly has no big integer, so q, r and t are small digit-array integers: little-endian i64 limbs in base 10^14, all of
;; them 0..10^14-1 except the top one, which carries the sign (r is negative at times). k, l and n stay small and are i64.
;; A big integer is an address: its limb count (i32) is at +0 and its limbs start at +8. Each has 16 KiB, room for 2047 limbs;
;; 1000 digits need about 800.
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 3)
  ;; Memory layout:
  ;;   0..7     iovec for fd_write      8..11  bytes-written result
  ;;   4096..   output buffer (flushed once at the end)
  ;;   0x4000.. seven big integers of 16 KiB each
  (global $out (mut i32) (i32.const 4096))
  (global $q i32 (i32.const 0x4000))
  (global $r i32 (i32.const 0x8000))
  (global $t i32 (i32.const 0xc000))
  (global $nr i32 (i32.const 0x10000))
  (global $a i32 (i32.const 0x14000))
  (global $rem i32 (i32.const 0x18000))
  (global $next i32 (i32.const 0x1c000))
  (global $base i64 (i64.const 100000000000000))

  (global $k (mut i64) (i64.const 1))
  (global $n (mut i64) (i64.const 3))
  (global $l (mut i64) (i64.const 3))

  ;; ---- output helpers ----
  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  (func $flush
    (i32.store (i32.const 0) (i32.const 4096))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 4096)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 4096)))

  ;; ---- big integers ----
  ;; limb i of x, 0 outside its limbs
  (func $limb (param $x i32) (param $i i32) (result i64)
    (if (result i64) (i32.lt_u (local.get $i) (i32.load (local.get $x)))
      (then (i64.load offset=8 (i32.add (local.get $x) (i32.shl (local.get $i) (i32.const 3)))))
      (else (i64.const 0))))

  ;; dst = x * mx + y * my + c (dst may be x or y)
  (func $linear (param $dst i32) (param $x i32) (param $mx i64) (param $y i32) (param $my i64) (param $c i64)
    (local $i i32) (local $len i32) (local $v i64) (local $m i64)
    (local.set $len (i32.load (local.get $x)))
    (if (i32.gt_u (i32.load (local.get $y)) (local.get $len))
      (then (local.set $len (i32.load (local.get $y)))))
    (block $done
      (loop $limbs
        (br_if $done (i32.ge_u (local.get $i) (local.get $len)))
        (local.set $v
          (i64.add (local.get $c)
            (i64.add
              (i64.mul (call $limb (local.get $x) (local.get $i)) (local.get $mx))
              (i64.mul (call $limb (local.get $y) (local.get $i)) (local.get $my)))))
        (local.set $c (i64.div_s (local.get $v) (global.get $base)))
        (local.set $m (i64.rem_s (local.get $v) (global.get $base)))
        (if (i64.lt_s (local.get $m) (i64.const 0)) ;; round down, not toward zero
          (then
            (local.set $m (i64.add (local.get $m) (global.get $base)))
            (local.set $c (i64.sub (local.get $c) (i64.const 1)))))
        (i64.store offset=8 (i32.add (local.get $dst) (i32.shl (local.get $i) (i32.const 3))) (local.get $m))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $limbs)))
    ;; the last carry is the top limb; drop zero limbs at the top, and fold a top limb of -1 into the one below
    (i64.store offset=8 (i32.add (local.get $dst) (i32.shl (local.get $len) (i32.const 3))) (local.get $c))
    (local.set $len (i32.add (local.get $len) (i32.const 1)))
    (i32.store (local.get $dst) (local.get $len))
    (block $trimmed
      (loop $trim
        (br_if $trimmed (i32.eqz (local.get $len)))
        (local.set $v (call $limb (local.get $dst) (i32.sub (local.get $len) (i32.const 1))))
        (if (i64.eq (local.get $v) (i64.const -1))
          (then
            (br_if $trimmed (i32.eq (local.get $len) (i32.const 1)))
            (local.set $i (i32.add (local.get $dst) (i32.shl (i32.sub (local.get $len) (i32.const 2)) (i32.const 3))))
            (i64.store offset=8 (local.get $i) (i64.sub (i64.load offset=8 (local.get $i)) (global.get $base))))
          (else
            (br_if $trimmed (i64.ne (local.get $v) (i64.const 0)))))
        (local.set $len (i32.sub (local.get $len) (i32.const 1)))
        (br $trim)))
    (i32.store (local.get $dst) (local.get $len)))

  (func $is_negative (param $x i32) (result i32)
    (i64.lt_s (call $limb (local.get $x) (i32.sub (i32.load (local.get $x)) (i32.const 1))) (i64.const 0)))

  ;; the three top limbs as a float (a limb below the first wraps to a huge index, so $limb gives 0)
  (func $top (param $x i32) (result f64) (local $len i32) (local $b f64)
    (local.set $len (i32.load (local.get $x)))
    (local.set $b (f64.convert_i64_s (global.get $base)))
    (f64.add
      (f64.mul
        (f64.add
          (f64.mul
            (f64.convert_i64_s (call $limb (local.get $x) (i32.sub (local.get $len) (i32.const 1))))
            (local.get $b))
          (f64.convert_i64_s (call $limb (local.get $x) (i32.sub (local.get $len) (i32.const 2)))))
        (local.get $b))
      (f64.convert_i64_s (call $limb (local.get $x) (i32.sub (local.get $len) (i32.const 3))))))

  ;; x / y rounded down, for a small quotient: estimated from the top limbs, then corrected with the exact remainder
  (func $floor_div (param $x i32) (param $y i32) (result i64) (local $ratio f64) (local $e i32) (local $quo i64)
    (local.set $ratio (f64.div (call $top (local.get $x)) (call $top (local.get $y))))
    (local.set $e (i32.sub (i32.load (local.get $x)) (i32.load (local.get $y))))
    (block $scaled
      (loop $scale
        (br_if $scaled (i32.eqz (local.get $e)))
        (if (i32.gt_s (local.get $e) (i32.const 0))
          (then
            (local.set $ratio (f64.mul (local.get $ratio) (f64.convert_i64_s (global.get $base))))
            (local.set $e (i32.sub (local.get $e) (i32.const 1))))
          (else
            (local.set $ratio (f64.div (local.get $ratio) (f64.convert_i64_s (global.get $base))))
            (local.set $e (i32.add (local.get $e) (i32.const 1)))))
        (br $scale)))
    (local.set $quo (i64.trunc_f64_s (local.get $ratio)))
    (call $linear (global.get $rem) (local.get $x) (i64.const 1)
      (local.get $y) (i64.sub (i64.const 0) (local.get $quo)) (i64.const 0))
    (block $not_negative
      (loop $down
        (br_if $not_negative (i32.eqz (call $is_negative (global.get $rem))))
        (local.set $quo (i64.sub (local.get $quo) (i64.const 1)))
        (call $linear (global.get $rem) (global.get $rem) (i64.const 1) (local.get $y) (i64.const 1) (i64.const 0))
        (br $down)))
    (block $done
      (loop $up
        (call $linear (global.get $next) (global.get $rem) (i64.const 1) (local.get $y) (i64.const -1) (i64.const 0))
        (br_if $done (call $is_negative (global.get $next)))
        (local.set $quo (i64.add (local.get $quo) (i64.const 1)))
        (call $linear (global.get $rem) (global.get $next) (i64.const 1) (global.get $next) (i64.const 0) (i64.const 0))
        (br $up)))
    (local.get $quo))

  ;; ---- the algorithm: the next digit of pi ----
  (func $next_digit (result i64) (local $result i64)
    (loop $forever
      ;; 4 * q + r - t < n * t
      (call $linear (global.get $a) (global.get $q) (i64.const 4) (global.get $r) (i64.const 1) (i64.const 0))
      (call $linear (global.get $a) (global.get $a) (i64.const 1)
        (global.get $t) (i64.sub (i64.const -1) (global.get $n)) (i64.const 0))
      (if (call $is_negative (global.get $a))
        (then
          (local.set $result (global.get $n))
          ;; nr = 10 * (r - n * t)
          (call $linear (global.get $nr) (global.get $r) (i64.const 10)
            (global.get $t) (i64.mul (i64.const -10) (global.get $n)) (i64.const 0))
          ;; n = 10 * (3 * q + r) // t - 10 * n
          (call $linear (global.get $a) (global.get $q) (i64.const 30) (global.get $r) (i64.const 10) (i64.const 0))
          (global.set $n
            (i64.sub (call $floor_div (global.get $a) (global.get $t)) (i64.mul (i64.const 10) (global.get $n))))
          (call $linear (global.get $q) (global.get $q) (i64.const 10) (global.get $q) (i64.const 0) (i64.const 0))
          (call $linear (global.get $r) (global.get $nr) (i64.const 1) (global.get $nr) (i64.const 0) (i64.const 0))
          (return (local.get $result))))
      ;; nr = (2 * q + r) * l
      (call $linear (global.get $nr) (global.get $q) (i64.shl (global.get $l) (i64.const 1))
        (global.get $r) (global.get $l) (i64.const 0))
      ;; n = (q * 7 * k + 2 + r * l) // (t * l)
      (call $linear (global.get $a) (global.get $q) (i64.mul (i64.const 7) (global.get $k))
        (global.get $r) (global.get $l) (i64.const 2))
      (call $linear (global.get $t) (global.get $t) (global.get $l) (global.get $t) (i64.const 0) (i64.const 0))
      (global.set $n (call $floor_div (global.get $a) (global.get $t)))
      (call $linear (global.get $q) (global.get $q) (global.get $k) (global.get $q) (i64.const 0) (i64.const 0))
      (call $linear (global.get $r) (global.get $nr) (i64.const 1) (global.get $nr) (i64.const 0) (i64.const 0))
      (global.set $l (i64.add (global.get $l) (i64.const 2)))
      (global.set $k (i64.add (global.get $k) (i64.const 1)))
      (br $forever))
    (unreachable))

  (func (export "_start") (local $count i32)
    ;; q = 1, r = 0, t = 1 (new memory is zero, so r already has no limbs)
    (i32.store (global.get $q) (i32.const 1))
    (i64.store offset=8 (global.get $q) (i64.const 1))
    (i32.store (global.get $t) (i32.const 1))
    (i64.store offset=8 (global.get $t) (i64.const 1))
    (loop $digits
      (call $putc (i32.add (i32.const 48) (i32.wrap_i64 (call $next_digit))))
      (local.set $count (i32.add (local.get $count) (i32.const 1)))
      (if (i32.eqz (i32.rem_u (local.get $count) (i32.const 40)))
        (then (call $putc (i32.const 10)))) ;; '\n'
      (br_if $digits (i32.lt_u (local.get $count) (i32.const 1000))))
    (call $flush)))
