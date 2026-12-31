;; Rosetta Code: Continued fraction - https://rosettacode.org/wiki/Continued_fraction
;; Transliterated from main_py.py (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; The shared output has 50 decimals, so the fraction is held exactly as P/Q in a small big-number type (128 i64 limbs of 9 decimal
;; digits): backward loop P, Q = b*Q, a*Q + P (temp = b / (a + temp)), then the 50 digits by long division with repeated
;; subtraction, rounded half to even. Memory: P at 0, Q at 1024, NP at 2048, T at 3072, R at 4096 (1024 bytes each), digits
;; (51 x i32) at 6144, output line at 7000, iovec at 8000, the three names at 9000.
(module
  (import "wasi_snapshot_preview1" "fd_write" (func $fd_write (param i32 i32 i32 i32) (result i32)))
  (memory (export "memory") 1)
  (data (i32.const 9000) "sqrt(2) ~ e       ~ pi      ~ ")

  ;; dst = src * k (limbwise with carry; dst may be src)
  (func $mul (param $dst i32) (param $src i32) (param $k i64)
    (local $i i32) (local $c i64) (local $v i64)
    (loop $l
      (local.set $v
        (i64.add (i64.mul (i64.load (i32.add (local.get $src) (i32.shl (local.get $i) (i32.const 3)))) (local.get $k)) (local.get $c)))
      (i64.store (i32.add (local.get $dst) (i32.shl (local.get $i) (i32.const 3)))
        (i64.rem_u (local.get $v) (i64.const 1000000000)))
      (local.set $c (i64.div_u (local.get $v) (i64.const 1000000000)))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $l (i32.lt_u (local.get $i) (i32.const 128)))))

  ;; dst = x + y
  (func $add (param $dst i32) (param $x i32) (param $y i32)
    (local $i i32) (local $c i64) (local $v i64) (local $o i32)
    (loop $l
      (local.set $o (i32.shl (local.get $i) (i32.const 3)))
      (local.set $v
        (i64.add
          (i64.add (i64.load (i32.add (local.get $x) (local.get $o))) (i64.load (i32.add (local.get $y) (local.get $o))))
          (local.get $c)))
      (i64.store (i32.add (local.get $dst) (local.get $o)) (i64.rem_u (local.get $v) (i64.const 1000000000)))
      (local.set $c (i64.div_u (local.get $v) (i64.const 1000000000)))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $l (i32.lt_u (local.get $i) (i32.const 128)))))

  ;; -1, 0 or 1
  (func $cmp (param $x i32) (param $y i32) (result i32)
    (local $i i32) (local $a i64) (local $b i64) (local $o i32)
    (local.set $i (i32.const 127))
    (loop $l
      (local.set $o (i32.shl (local.get $i) (i32.const 3)))
      (local.set $a (i64.load (i32.add (local.get $x) (local.get $o))))
      (local.set $b (i64.load (i32.add (local.get $y) (local.get $o))))
      (if (i64.ne (local.get $a) (local.get $b))
        (then (return (select (i32.const -1) (i32.const 1) (i64.lt_u (local.get $a) (local.get $b))))))
      (local.set $i (i32.sub (local.get $i) (i32.const 1)))
      (br_if $l (i32.ge_s (local.get $i) (i32.const 0))))
    (i32.const 0))

  ;; x = x - y (x >= y)
  (func $sub (param $x i32) (param $y i32)
    (local $i i32) (local $borrow i64) (local $v i64) (local $o i32)
    (loop $l
      (local.set $o (i32.shl (local.get $i) (i32.const 3)))
      (local.set $v
        (i64.sub
          (i64.sub (i64.load (i32.add (local.get $x) (local.get $o))) (i64.load (i32.add (local.get $y) (local.get $o))))
          (local.get $borrow)))
      (if (i64.lt_s (local.get $v) (i64.const 0))
        (then (local.set $v (i64.add (local.get $v) (i64.const 1000000000))) (local.set $borrow (i64.const 1)))
        (else (local.set $borrow (i64.const 0))))
      (i64.store (i32.add (local.get $x) (local.get $o)) (local.get $v))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $l (i32.lt_u (local.get $i) (i32.const 128)))))

  (func $zero (param $p i32)
    (local $i i32)
    (loop $l
      (i64.store (i32.add (local.get $p) (i32.shl (local.get $i) (i32.const 3))) (i64.const 0))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $l (i32.lt_u (local.get $i) (i32.const 128)))))

  (func $copy (param $dst i32) (param $src i32)
    (local $i i32) (local $o i32)
    (loop $l
      (local.set $o (i32.shl (local.get $i) (i32.const 3)))
      (i64.store (i32.add (local.get $dst) (local.get $o)) (i64.load (i32.add (local.get $src) (local.get $o))))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $l (i32.lt_u (local.get $i) (i32.const 128)))))

  ;; a of term n: kind 0 sqrt(2), 1 Napier's constant, 2 pi (n = 0 gives a0)
  (func $coefA (param $kind i32) (param $n i32) (result i64)
    (if (i32.eqz (local.get $kind))
      (then (return (select (i64.const 2) (i64.const 1) (i32.gt_s (local.get $n) (i32.const 0))))))
    (if (i32.eq (local.get $kind) (i32.const 1))
      (then (return (select (i64.extend_i32_s (local.get $n)) (i64.const 2) (i32.gt_s (local.get $n) (i32.const 0))))))
    (select (i64.const 6) (i64.const 3) (i32.gt_s (local.get $n) (i32.const 0))))

  ;; b of term n
  (func $coefB (param $kind i32) (param $n i32) (result i64)
    (local $m i64)
    (if (i32.eqz (local.get $kind)) (then (return (i64.const 1))))
    (if (i32.eq (local.get $kind) (i32.const 1))
      (then (return (select (i64.extend_i32_s (i32.sub (local.get $n) (i32.const 1))) (i64.const 1)
                            (i32.gt_s (local.get $n) (i32.const 1))))))
    (local.set $m (i64.extend_i32_s (i32.sub (i32.mul (local.get $n) (i32.const 2)) (i32.const 1))))
    (i64.mul (local.get $m) (local.get $m)))

  ;; computes one line into the output buffer at 7000 and writes it
  (func $calc (param $kind i32)
    (local $ni i32) (local $k i32) (local $dg i32) (local $c i32) (local $o i32) (local $d i32)
    (call $zero (i32.const 0))
    (call $zero (i32.const 1024))
    (i64.store (i32.const 1024) (i64.const 1))
    (local.set $ni (i32.const 200))
    (loop $l
      (call $mul (i32.const 2048) (i32.const 1024) (call $coefB (local.get $kind) (local.get $ni)))
      (call $mul (i32.const 3072) (i32.const 1024) (call $coefA (local.get $kind) (local.get $ni)))
      (call $add (i32.const 1024) (i32.const 3072) (i32.const 0))
      (call $copy (i32.const 0) (i32.const 2048))
      (local.set $ni (i32.sub (local.get $ni) (i32.const 1)))
      (br_if $l (i32.ge_s (local.get $ni) (i32.const 1))))
    (call $mul (i32.const 3072) (i32.const 1024) (call $coefA (local.get $kind) (i32.const 0)))
    (call $add (i32.const 4096) (i32.const 3072) (i32.const 0))
    (local.set $k (i32.const 0))
    (loop $dl
      (if (i32.gt_s (local.get $k) (i32.const 0))
        (then (call $mul (i32.const 4096) (i32.const 4096) (i64.const 10))))
      (local.set $dg (i32.const 0))
      (block $done
        (loop $sl
          (br_if $done (i32.lt_s (call $cmp (i32.const 4096) (i32.const 1024)) (i32.const 0)))
          (call $sub (i32.const 4096) (i32.const 1024))
          (local.set $dg (i32.add (local.get $dg) (i32.const 1)))
          (br $sl)))
      (i32.store (i32.add (i32.const 6144) (i32.shl (local.get $k) (i32.const 2))) (local.get $dg))
      (local.set $k (i32.add (local.get $k) (i32.const 1)))
      (br_if $dl (i32.lt_u (local.get $k) (i32.const 51))))
    ;; round half to even
    (call $mul (i32.const 3072) (i32.const 4096) (i64.const 2))
    (local.set $c (call $cmp (i32.const 3072) (i32.const 1024)))
    (if (i32.or (i32.gt_s (local.get $c) (i32.const 0))
                (i32.and (i32.eqz (local.get $c)) (i32.and (i32.load (i32.const 6344)) (i32.const 1))))
      (then
        (local.set $k (i32.const 50))
        (block $out
          (loop $cl
            (local.set $o (i32.add (i32.const 6144) (i32.shl (local.get $k) (i32.const 2))))
            (local.set $d (i32.add (i32.load (local.get $o)) (i32.const 1)))
            (if (i32.lt_u (local.get $d) (i32.const 10))
              (then (i32.store (local.get $o) (local.get $d)) (br $out)))
            (i32.store (local.get $o) (i32.const 0))
            (local.set $k (i32.sub (local.get $k) (i32.const 1)))
            (br_if $cl (i32.ge_s (local.get $k) (i32.const 0)))))))
    ;; build the line: 10 bytes of name, digit, '.', 50 digits, newline
    (memory.copy (i32.const 7000) (i32.add (i32.const 9000) (i32.mul (local.get $kind) (i32.const 10))) (i32.const 10))
    (i32.store8 (i32.const 7010) (i32.add (i32.const 48) (i32.load (i32.const 6144))))
    (i32.store8 (i32.const 7011) (i32.const 46))
    (local.set $k (i32.const 1))
    (loop $ol
      (i32.store8 (i32.add (i32.const 7011) (local.get $k))
        (i32.add (i32.const 48) (i32.load (i32.add (i32.const 6144) (i32.shl (local.get $k) (i32.const 2))))))
      (local.set $k (i32.add (local.get $k) (i32.const 1)))
      (br_if $ol (i32.lt_u (local.get $k) (i32.const 51))))
    (i32.store8 (i32.const 7062) (i32.const 10))
    (i32.store (i32.const 8000) (i32.const 7000))
    (i32.store (i32.const 8004) (i32.const 63))
    (drop (call $fd_write (i32.const 1) (i32.const 8000) (i32.const 1) (i32.const 8016))))

  (func (export "_start")
    (call $calc (i32.const 0))
    (call $calc (i32.const 1))
    (call $calc (i32.const 2)))
)
