;; Rosetta Code: Arithmetic derivative - https://rosettacode.org/wiki/Arithmetic_derivative
;; Transliterated from main_py.py (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; D uses only the number of prime factors and the first two, so $primeFactors keeps just those (globals $nf, $f0, $f1) instead of a list.
;; A whole-number f64 up to 2e20 is printed from its high and low 32 bits by repeated division by 10 ($put_whole).
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7     iovec for fd_write      8..11  bytes-written result
  ;;   64..     "D(10^" (5)             80..   ") / 7 = " (8)       100..107  the wheel increments 4 2 4 2 4 6 2 6
  ;;   200..223 digit scratch           4096.. output buffer (flushed once at the end)
  (data (i32.const 64) "D(10^")
  (data (i32.const 80) ") / 7 = ")
  (data (i32.const 100) "\04\02\04\02\04\06\02\06")
  (global $out (mut i32) (i32.const 4096))
  (global $nf (mut i32) (i32.const 0))
  (global $f0 (mut i64) (i64.const 0))
  (global $f1 (mut i64) (i64.const 0))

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

  ;; a signed integer, right-aligned in $width columns
  (func $put_i64_padded (param $v i64) (param $width i32)
    (local $neg i32) (local $len i32) (local $pad i32)
    (if (i64.lt_s (local.get $v) (i64.const 0))
      (then (local.set $neg (i32.const 1)) (local.set $v (i64.sub (i64.const 0) (local.get $v)))))
    (loop $dig
      (i32.store8 (i32.add (i32.const 200) (local.get $len))
        (i32.add (i32.const 48) (i32.wrap_i64 (i64.rem_u (local.get $v) (i64.const 10)))))
      (local.set $len (i32.add (local.get $len) (i32.const 1)))
      (local.set $v (i64.div_u (local.get $v) (i64.const 10)))
      (br_if $dig (i64.ne (local.get $v) (i64.const 0))))
    (local.set $pad (i32.sub (i32.sub (local.get $width) (local.get $len)) (local.get $neg)))
    (block $padded
      (loop $sp
        (br_if $padded (i32.le_s (local.get $pad) (i32.const 0)))
        (call $putc (i32.const 32))
        (local.set $pad (i32.sub (local.get $pad) (i32.const 1)))
        (br $sp)))
    (if (local.get $neg) (then (call $putc (i32.const 45))))
    (loop $out
      (local.set $len (i32.sub (local.get $len) (i32.const 1)))
      (call $putc (i32.load8_u (i32.add (i32.const 200) (local.get $len))))
      (br_if $out (i32.gt_s (local.get $len) (i32.const 0)))))

  ;; a whole-number f64 >= 0 as decimal digits
  (func $put_whole (param $x f64)
    (local $hi i64) (local $lo i64) (local $t i64) (local $len i32)
    (local.set $hi (i64.trunc_f64_u (f64.div (local.get $x) (f64.const 4294967296))))
    (local.set $lo (i64.trunc_f64_u (f64.sub (local.get $x)
      (f64.mul (f64.convert_i64_u (local.get $hi)) (f64.const 4294967296)))))
    (block $done
      (loop $dig
        (br_if $done (i32.and (i64.eqz (local.get $hi)) (i64.eqz (local.get $lo))))
        (local.set $t (i64.add
          (i64.mul (i64.rem_u (local.get $hi) (i64.const 10)) (i64.const 4294967296))
          (local.get $lo)))
        (local.set $hi (i64.div_u (local.get $hi) (i64.const 10)))
        (local.set $lo (i64.div_u (local.get $t) (i64.const 10)))
        (i32.store8 (i32.add (i32.const 200) (local.get $len))
          (i32.add (i32.const 48) (i32.wrap_i64 (i64.rem_u (local.get $t) (i64.const 10)))))
        (local.set $len (i32.add (local.get $len) (i32.const 1)))
        (br $dig)))
    (if (i32.eqz (local.get $len))
      (then (call $putc (i32.const 48)))
      (else
        (loop $out
          (local.set $len (i32.sub (local.get $len) (i32.const 1)))
          (call $putc (i32.load8_u (i32.add (i32.const 200) (local.get $len))))
          (br_if $out (i32.gt_s (local.get $len) (i32.const 0)))))))

  ;; ---- prime factors: only the count and the first two are kept ----
  (func $addf (param $p i64)
    (if (i32.eqz (global.get $nf))
      (then (global.set $f0 (local.get $p)))
      (else (if (i32.eq (global.get $nf) (i32.const 1))
        (then (global.set $f1 (local.get $p))))))
    (global.set $nf (i32.add (global.get $nf) (i32.const 1))))

  ;; divides every factor p out of n, recording each, and returns what is left
  (func $strip (param $n i64) (param $p i64) (result i64)
    (loop $again
      (if (i64.eqz (i64.rem_u (local.get $n) (local.get $p)))
        (then
          (call $addf (local.get $p))
          (local.set $n (i64.div_u (local.get $n) (local.get $p)))
          (br $again))))
    (local.get $n))

  (func $primeFactors (param $n i64)
    (local $k i64) (local $i i32)
    (global.set $nf (i32.const 0))
    (if (i64.lt_u (local.get $n) (i64.const 2)) (then (return)))
    (local.set $n (call $strip (local.get $n) (i64.const 2)))
    (local.set $n (call $strip (local.get $n) (i64.const 3)))
    (local.set $n (call $strip (local.get $n) (i64.const 5)))
    (local.set $k (i64.const 7))
    (block $done
      (loop $lp
        (br_if $done (i64.gt_u (i64.mul (local.get $k) (local.get $k)) (local.get $n)))
        (if (i64.eqz (i64.rem_u (local.get $n) (local.get $k)))
          (then
            (call $addf (local.get $k))
            (local.set $n (i64.div_u (local.get $n) (local.get $k))))
          (else
            (local.set $k (i64.add (local.get $k)
              (i64.extend_i32_u (i32.load8_u (i32.add (i32.const 100) (local.get $i))))))
            (local.set $i (i32.and (i32.add (local.get $i) (i32.const 1)) (i32.const 7)))))
        (br $lp)))
    (if (i64.gt_u (local.get $n) (i64.const 1)) (then (call $addf (local.get $n)))))

  ;; the arithmetic derivative of n, in doubles
  (func $D (param $n f64) (result f64)
    (local $first f64) (local $d f64)
    (if (f64.lt (local.get $n) (f64.const 0))
      (then (return (f64.neg (call $D (f64.neg (local.get $n)))))))
    (if (f64.lt (local.get $n) (f64.const 2)) (then (return (f64.const 0))))
    (if (f64.lt (local.get $n) (f64.const 1e19))
      (then (call $primeFactors (i64.trunc_f64_u (local.get $n))))
      (else
        (call $primeFactors (i64.trunc_f64_u (f64.div (local.get $n) (f64.const 100))))
        (call $addf (i64.const 2))
        (call $addf (i64.const 2))
        (call $addf (i64.const 5))
        (call $addf (i64.const 5))))
    (if (i32.eq (global.get $nf) (i32.const 1)) (then (return (f64.const 1))))
    (if (i32.eq (global.get $nf) (i32.const 2))
      (then (return (f64.convert_i64_u (i64.add (global.get $f0) (global.get $f1))))))
    (local.set $first (f64.convert_i64_u (global.get $f0)))
    (local.set $d (f64.div (local.get $n) (local.get $first)))
    (f64.add (f64.mul (call $D (local.get $d)) (local.get $first)) (local.get $d)))

  (func $main (export "_start")
    (local $n i32) (local $m i32) (local $pow f64)
    (local.set $n (i32.const -99))
    (loop $rows
      (call $put_i64_padded
        (i64.trunc_f64_s (call $D (f64.convert_i32_s (local.get $n)))) (i32.const 4))
      (call $putc (i32.const 32))
      (if (i32.eqz (i32.rem_s (i32.add (local.get $n) (i32.const 100)) (i32.const 10)))
        (then (call $putc (i32.const 10))))
      (local.set $n (i32.add (local.get $n) (i32.const 1)))
      (br_if $rows (i32.le_s (local.get $n) (i32.const 100))))
    (call $putc (i32.const 10))
    (local.set $pow (f64.const 1))
    (local.set $m (i32.const 1))
    (loop $stretch
      (local.set $pow (f64.mul (local.get $pow) (f64.const 10)))
      (call $puts (i32.const 64) (i32.const 5))
      (call $put_i64_padded (i64.extend_i32_s (local.get $m)) (i32.const 2))
      (call $puts (i32.const 80) (i32.const 8))
      (call $put_whole (f64.div (call $D (local.get $pow)) (f64.const 7)))
      (call $putc (i32.const 10))
      (local.set $m (i32.add (local.get $m) (i32.const 1)))
      (br_if $stretch (i32.le_s (local.get $m) (i32.const 20))))
    (call $flush))
)
