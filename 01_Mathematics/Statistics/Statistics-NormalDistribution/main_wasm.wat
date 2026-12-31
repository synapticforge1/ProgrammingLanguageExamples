;; Rosetta Code: Statistics/Normal distribution - https://rosettacode.org/wiki/Statistics/Normal_distribution
;; Transliterated from main_py.py (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; Shared data (D29): uniform values u = state / 2147483647 from the minstd generator (state starts at 1, state = state * 48271 mod 2147483647).
;; Box-Muller: each pair u1, u2 gives mean + r * cos(2 pi u2), then mean + r * sin(2 pi u2), with r = stddev * sqrt(-2 ln u1).
;; Nine decimals (D74): later ones depend on the order of the additions and on the math library.
;; Native support: none (WASI preview 1 has random_get for uniform random bytes only).
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 14)
  ;; Memory layout:
  ;;   0..7 iovec for fd_write   8..11 bytes-written result   16..159 text pieces   256..455 the 50 bin counts (i32)
  ;;   4096.. output buffer (flushed once at the end)   65536..865535 the 100000 values (f64)
  (data (i32.const 16) "Sample mean = ")          ;; 14 bytes
  (data (i32.const 32) "; Stddev = ")             ;; 11
  (data (i32.const 48) "; max = ")                ;; 8
  (data (i32.const 64) "; min = ")                ;; 8
  (data (i32.const 80) " for 100000 values\n")    ;; 19
  (data (i32.const 100) "Histogram data:\n")      ;; 16
  (data (i32.const 120) "Bin ")                   ;; 4
  (data (i32.const 128) ": [")                    ;; 3
  (data (i32.const 136) ", ")                     ;; 2
  (data (i32.const 144) "] Count: ")              ;; 9

  (global $out (mut i32) (i32.const 4096))
  (global $state (mut i64) (i64.const 1))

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

  (func $put_int (param $v i64)
    (if (i64.ge_u (local.get $v) (i64.const 10))
      (then (call $put_int (i64.div_u (local.get $v) (i64.const 10)))))
    (call $putc (i32.add (i32.const 48) (i32.wrap_i64 (i64.rem_u (local.get $v) (i64.const 10))))))

  ;; Note (WebAssembly): there is no float-to-text conversion, so x >= 0 is rounded to a whole number of units of 1 / scale
  ;; (scale = 10^decimals), whose digits are written with the point in between. The values here are never exact ties.
  (func $put_fixed (param $x f64) (param $scale i64)
    (local $v i64)
    (local.set $v (i64.trunc_f64_s (f64.nearest (f64.mul (local.get $x) (f64.convert_i64_s (local.get $scale))))))
    (call $put_int (i64.div_u (local.get $v) (local.get $scale)))
    (call $putc (i32.const 46))
    (loop $d
      (local.set $v (i64.rem_u (local.get $v) (local.get $scale)))
      (local.set $scale (i64.div_u (local.get $scale) (i64.const 10)))
      (call $putc (i32.add (i32.const 48) (i32.wrap_i64 (i64.div_u (local.get $v) (local.get $scale)))))
      (br_if $d (i64.gt_u (local.get $scale) (i64.const 1)))))

  ;; ---- logarithm, sine and cosine ----
  ;; Note (WebAssembly): there is no logarithm, sine or cosine instruction and WASI offers none, so $ln, $sin and $cos compute them.

  ;; ln x for 0 < x < 1: x = m * 2^k with m from sqrt(1/2) to sqrt(2), and ln m = 2 (s + s^3/3 + s^5/5 + ...), s = (m-1) / (m+1).
  (func $ln (param $m f64) (result f64)
    (local $k f64) (local $s f64) (local $z f64) (local $sum f64) (local $i f64)
    (block $done (loop $scale
      (br_if $done (f64.ge (local.get $m) (f64.const 0.7071067811865476)))
      (local.set $m (f64.mul (local.get $m) (f64.const 2)))
      (local.set $k (f64.sub (local.get $k) (f64.const 1)))
      (br $scale)))
    (local.set $s (f64.div (f64.sub (local.get $m) (f64.const 1)) (f64.add (local.get $m) (f64.const 1))))
    (local.set $z (f64.mul (local.get $s) (local.get $s)))
    (local.set $i (f64.const 25))
    (loop $term
      (local.set $sum (f64.mul (local.get $z) (f64.add (local.get $sum) (f64.div (f64.const 1) (local.get $i)))))
      (local.set $i (f64.sub (local.get $i) (f64.const 2)))
      (br_if $term (f64.gt (local.get $i) (f64.const 1))))
    (f64.add
      (f64.mul (local.get $k) (f64.const 0.6931471805599453))
      (f64.mul (f64.const 2) (f64.add (local.get $s) (f64.mul (local.get $s) (local.get $sum))))))

  ;; first + the terms that follow it: each is the one before times -r^2 / (k (k+1)), with k = k0, k0 + 2, ...
  (func $series (param $first f64) (param $r f64) (param $k f64) (result f64)
    (local $term f64) (local $sum f64)
    (local.set $term (local.get $first))
    (loop $next
      (local.set $term (f64.div
        (f64.mul (local.get $term) (f64.neg (f64.mul (local.get $r) (local.get $r))))
        (f64.mul (local.get $k) (f64.add (local.get $k) (f64.const 1)))))
      (local.set $sum (f64.add (local.get $sum) (local.get $term)))
      (local.set $k (f64.add (local.get $k) (f64.const 2)))
      (br_if $next (f64.gt (f64.abs (local.get $term)) (f64.const 1e-20))))
    (f64.add (local.get $first) (local.get $sum)))

  ;; sin(x + q pi/2) for 0 <= x <= 2 pi: n quarter turns are taken off x, which leaves |r| <= pi/4, and n + q picks the series.
  ;; pi/2 = 1.5707963267341256 (33 bits, so n times it is exact) + 6.077100506506192e-11
  (func $sin_turned (param $x f64) (param $q i32) (result f64)
    (local $n f64) (local $r f64) (local $y f64)
    (local.set $n (f64.nearest (f64.mul (local.get $x) (f64.const 0.6366197723675814))))
    (local.set $r (f64.sub
      (f64.sub (local.get $x) (f64.mul (local.get $n) (f64.const 0x1.921fb544p+0)))
      (f64.mul (local.get $n) (f64.const 0x1.0b4611a626331p-34))))
    (local.set $q (i32.add (local.get $q) (i32.trunc_f64_s (local.get $n))))
    (if (i32.and (local.get $q) (i32.const 1))
      (then (local.set $y (call $series (f64.const 1) (local.get $r) (f64.const 1))))
      (else (local.set $y (call $series (local.get $r) (local.get $r) (f64.const 2)))))
    (if (result f64) (i32.and (local.get $q) (i32.const 2))
      (then (f64.neg (local.get $y)))
      (else (local.get $y))))

  (func $sin (param $x f64) (result f64) (call $sin_turned (local.get $x) (i32.const 0)))
  (func $cos (param $x f64) (result f64) (call $sin_turned (local.get $x) (i32.const 1)))

  ;; ---- the data ----
  ;; the next uniform value, never 0
  (func $uniform (result f64)
    (global.set $state (i64.rem_u (i64.mul (global.get $state) (i64.const 48271)) (i64.const 2147483647)))
    (f64.div (f64.convert_i64_u (global.get $state)) (f64.const 2147483647)))

  ;; address of value i
  (func $at (param $i i32) (result i32)
    (i32.add (i32.const 65536) (i32.shl (local.get $i) (i32.const 3))))

  ;; address of bin i
  (func $bin (param $i i32) (result i32)
    (i32.add (i32.const 256) (i32.shl (local.get $i) (i32.const 2))))

  ;; size is even
  (func $normal_values (param $mean f64) (param $stddev f64) (param $size i32)
    (local $i i32) (local $r f64) (local $angle f64)
    (loop $next
      (local.set $r (f64.mul (local.get $stddev) (f64.sqrt (f64.mul (f64.const -2) (call $ln (call $uniform))))))
      (local.set $angle (f64.mul (f64.const 6.283185307179586) (call $uniform)))
      (f64.store (call $at (local.get $i))
        (f64.add (local.get $mean) (f64.mul (local.get $r) (call $cos (local.get $angle)))))
      (f64.store (call $at (i32.add (local.get $i) (i32.const 1)))
        (f64.add (local.get $mean) (f64.mul (local.get $r) (call $sin (local.get $angle)))))
      (local.set $i (i32.add (local.get $i) (i32.const 2)))
      (br_if $next (i32.lt_s (local.get $i) (local.get $size)))))

  (func (export "_start")
    (local $size i32) (local $i i32) (local $index i32)
    (local $x f64) (local $mn f64) (local $sd f64) (local $min f64) (local $max f64) (local $width f64) (local $start f64)
    (local.set $size (i32.const 100000))
    (call $normal_values (f64.const 50) (f64.const 4) (local.get $size))

    (local.set $min (f64.const inf))
    (local.set $max (f64.const -inf))
    (loop $l1
      (local.set $x (f64.load (call $at (local.get $i))))
      (local.set $mn (f64.add (local.get $mn) (local.get $x)))
      (local.set $min (f64.min (local.get $min) (local.get $x)))
      (local.set $max (f64.max (local.get $max) (local.get $x)))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $l1 (i32.lt_s (local.get $i) (local.get $size))))
    (local.set $mn (f64.div (local.get $mn) (f64.convert_i32_s (local.get $size))))
    (local.set $i (i32.const 0))
    (loop $l2
      (local.set $x (f64.sub (f64.load (call $at (local.get $i))) (local.get $mn)))
      (local.set $sd (f64.add (local.get $sd) (f64.mul (local.get $x) (local.get $x))))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $l2 (i32.lt_s (local.get $i) (local.get $size))))
    (local.set $sd (f64.sqrt (f64.div (local.get $sd) (f64.convert_i32_s (local.get $size)))))

    (call $puts (i32.const 16) (i32.const 14))
    (call $put_fixed (local.get $mn) (i64.const 1000000000))
    (call $puts (i32.const 32) (i32.const 11))
    (call $put_fixed (local.get $sd) (i64.const 1000000000))
    (call $puts (i32.const 48) (i32.const 8))
    (call $put_fixed (local.get $max) (i64.const 1000000000))
    (call $puts (i32.const 64) (i32.const 8))
    (call $put_fixed (local.get $min) (i64.const 1000000000))
    (call $puts (i32.const 80) (i32.const 19))

    ;; Histogram calculation
    (local.set $width (f64.div (f64.sub (local.get $max) (local.get $min)) (f64.const 50)))
    (local.set $i (i32.const 0))
    (loop $l3
      (local.set $index (i32.trunc_f64_s
        (f64.div (f64.sub (f64.load (call $at (local.get $i))) (local.get $min)) (local.get $width))))
      (if (i32.gt_s (local.get $index) (i32.const 49)) ;; the largest value lies on the last edge
        (then (local.set $index (i32.const 49))))
      (i32.store (call $bin (local.get $index)) (i32.add (i32.load (call $bin (local.get $index))) (i32.const 1)))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $l3 (i32.lt_s (local.get $i) (local.get $size))))

    (call $puts (i32.const 100) (i32.const 16))
    (local.set $index (i32.const 0))
    (loop $l4
      (local.set $start (f64.add (local.get $min) (f64.mul (f64.convert_i32_s (local.get $index)) (local.get $width))))
      (call $puts (i32.const 120) (i32.const 4))
      (call $put_int (i64.extend_i32_u (i32.add (local.get $index) (i32.const 1))))
      (call $puts (i32.const 128) (i32.const 3))
      (call $put_fixed (local.get $start) (i64.const 100))
      (call $puts (i32.const 136) (i32.const 2))
      (call $put_fixed (f64.add (local.get $start) (local.get $width)) (i64.const 100))
      (call $puts (i32.const 144) (i32.const 9))
      (call $put_int (i64.extend_i32_u (i32.load (call $bin (local.get $index)))))
      (call $putc (i32.const 10))
      (local.set $index (i32.add (local.get $index) (i32.const 1)))
      (br_if $l4 (i32.lt_s (local.get $index) (i32.const 50))))
    (call $flush)))
