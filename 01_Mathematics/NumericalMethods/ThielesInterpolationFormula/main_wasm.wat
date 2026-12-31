;; Rosetta Code: Thiele's interpolation formula - https://rosettacode.org/wiki/Thiele's_interpolation_formula
;; Transliterated from main_py.py (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; The 10 printed decimals are the stable ones: reciprocal differences magnify rounding, so later ones depend on the math library (D74).
;; $sin and $cos reduce x to [-pi/4, pi/4] (pi/2 split in two parts) and sum the Taylor series until the terms no longer matter.
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout (each table row holds 32 f64 = 256 bytes):
  ;;   0..7 iovec for fd_write   8..11 bytes-written result   256 x_val   512 t_sin   768 t_cos   1024 t_tan
  ;;   1280, 1536, 1792 rho0 of the sin, cos and tan inverse   4096.. output buffer   8192..16383 rho (32 rows of 32 f64)
  (global $out (mut i32) (i32.const 4096))

  ;; ---- output helpers ----
  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  (func $flush
    (i32.store (i32.const 0) (i32.const 4096))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 4096)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 4096)))

  ;; x (0 <= x < 10) with 10 decimals (never an exact tie here) and a newline
  (func $put_fixed10 (param $x f64)
    (local $v i64) (local $scale i64)
    (local.set $scale (i64.const 10000000000))
    (local.set $v (i64.trunc_f64_s (f64.nearest (f64.mul (local.get $x) (f64.const 1e10)))))
    (call $putc (i32.add (i32.const 48) (i32.wrap_i64 (i64.div_u (local.get $v) (local.get $scale)))))
    (call $putc (i32.const 46))
    (loop $d
      (local.set $v (i64.rem_u (local.get $v) (local.get $scale)))
      (local.set $scale (i64.div_u (local.get $scale) (i64.const 10)))
      (call $putc (i32.add (i32.const 48) (i32.wrap_i64 (i64.div_u (local.get $v) (local.get $scale)))))
      (br_if $d (i64.gt_u (local.get $scale) (i64.const 1))))
    (call $putc (i32.const 10)))

  ;; ---- sine and cosine ----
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

  ;; pi/2 - x, with pi/2 = 1.5707963267341256 (33 bits) + 6.077100506506192e-11
  (func $co (param $x f64) (result f64)
    (f64.add (f64.sub (f64.const 0x1.921fb544p+0) (local.get $x)) (f64.const 0x1.0b4611a626331p-34)))

  ;; Note (WebAssembly): there is no sine or cosine instruction and WASI offers none, so $sin and $cos compute them (0 <= x <= pi/2).
  (func $sin (param $x f64) (result f64)
    (if (result f64) (f64.gt (local.get $x) (f64.const 0.7853981633974483))
      (then (call $series (f64.const 1) (call $co (local.get $x)) (f64.const 1)))
      (else (call $series (local.get $x) (local.get $x) (f64.const 2)))))

  (func $cos (param $x f64) (result f64)
    (local $r f64)
    (if (f64.gt (local.get $x) (f64.const 0.7853981633974483))
      (then
        (local.set $r (call $co (local.get $x)))
        (return (call $series (local.get $r) (local.get $r) (f64.const 2)))))
    (call $series (f64.const 1) (local.get $x) (f64.const 1)))

  ;; ---- Thiele ----
  ;; address of entry i of the table at p
  (func $at (param $p i32) (param $i i32) (result i32)
    (i32.add (local.get $p) (i32.shl (local.get $i) (i32.const 3))))

  ;; address of rho[j][i]
  (func $rho (param $j i32) (param $i i32) (result i32)
    (i32.add (i32.const 8192)
      (i32.shl (i32.add (i32.shl (local.get $j) (i32.const 5)) (local.get $i)) (i32.const 3))))

  ;; x[a] - x[b]
  (func $diff (param $x i32) (param $a i32) (param $b i32) (result f64)
    (f64.sub (f64.load (call $at (local.get $x) (local.get $a))) (f64.load (call $at (local.get $x) (local.get $b)))))

  ;; fills rho for the columns x and y (n = 32) and copies its top row to rho0
  (func $thiele_interpolator (param $x i32) (param $y i32) (param $rho0 i32)
    (local $i i32) (local $j i32)
    (loop $l0
      (f64.store (call $rho (local.get $i) (i32.const 0)) (f64.load (call $at (local.get $y) (local.get $i))))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $l0 (i32.lt_s (local.get $i) (i32.const 32))))
    (local.set $i (i32.const 0))
    (loop $l1
      (f64.store (call $rho (local.get $i) (i32.const 1))
        (f64.div
          (call $diff (local.get $x) (local.get $i) (i32.add (local.get $i) (i32.const 1)))
          (f64.sub
            (f64.load (call $rho (local.get $i) (i32.const 0)))
            (f64.load (call $rho (i32.add (local.get $i) (i32.const 1)) (i32.const 0))))))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $l1 (i32.lt_s (local.get $i) (i32.const 31))))
    (local.set $i (i32.const 2))
    (loop $li
      (local.set $j (i32.const 0))
      (loop $lj
        (f64.store (call $rho (local.get $j) (local.get $i))
          (f64.add
            (f64.div
              (call $diff (local.get $x) (local.get $j) (i32.add (local.get $j) (local.get $i)))
              (f64.sub
                (f64.load (call $rho (local.get $j) (i32.sub (local.get $i) (i32.const 1))))
                (f64.load (call $rho (i32.add (local.get $j) (i32.const 1)) (i32.sub (local.get $i) (i32.const 1))))))
            (f64.load (call $rho (i32.add (local.get $j) (i32.const 1)) (i32.sub (local.get $i) (i32.const 2))))))
        (local.set $j (i32.add (local.get $j) (i32.const 1)))
        (br_if $lj (i32.lt_s (local.get $j) (i32.sub (i32.const 32) (local.get $i)))))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $li (i32.lt_s (local.get $i) (i32.const 32))))
    (local.set $i (i32.const 0))
    (loop $lc
      (f64.store (call $at (local.get $rho0) (local.get $i)) (f64.load (call $rho (i32.const 0) (local.get $i))))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $lc (i32.lt_s (local.get $i) (i32.const 32)))))

  (func $interpolate (param $x i32) (param $y i32) (param $rho0 i32) (param $xin f64) (result f64)
    (local $a f64) (local $i i32)
    (local.set $i (i32.const 31))
    (loop $l
      (local.set $a (f64.div
        (f64.sub (local.get $xin) (f64.load (call $at (local.get $x) (i32.sub (local.get $i) (i32.const 1)))))
        (f64.add
          (call $diff (local.get $rho0) (local.get $i) (i32.sub (local.get $i) (i32.const 2)))
          (local.get $a))))
      (local.set $i (i32.sub (local.get $i) (i32.const 1)))
      (br_if $l (i32.gt_s (local.get $i) (i32.const 1))))
    (f64.add (f64.load (local.get $y))
      (f64.div
        (f64.sub (local.get $xin) (f64.load (local.get $x)))
        (f64.add (f64.load (call $at (local.get $rho0) (i32.const 1))) (local.get $a)))))

  (func (export "_start")
    (local $i i32) (local $x f64) (local $s f64) (local $c f64)
    ;; task 1: build 32 row trig table
    (loop $l
      (local.set $x (f64.mul (f64.convert_i32_s (local.get $i)) (f64.const 0.05)))
      (local.set $s (call $sin (local.get $x)))
      (local.set $c (call $cos (local.get $x)))
      (f64.store (call $at (i32.const 256) (local.get $i)) (local.get $x))
      (f64.store (call $at (i32.const 512) (local.get $i)) (local.get $s))
      (f64.store (call $at (i32.const 768) (local.get $i)) (local.get $c))
      (f64.store (call $at (i32.const 1024) (local.get $i)) (f64.div (local.get $s) (local.get $c)))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $l (i32.lt_s (local.get $i) (i32.const 32))))
    ;; task 2: define inverses
    (call $thiele_interpolator (i32.const 512) (i32.const 256) (i32.const 1280))
    (call $thiele_interpolator (i32.const 768) (i32.const 256) (i32.const 1536))
    (call $thiele_interpolator (i32.const 1024) (i32.const 256) (i32.const 1792))
    ;; task 3: demonstrate identities
    (call $put_fixed10 (f64.mul (f64.const 6)
      (call $interpolate (i32.const 512) (i32.const 256) (i32.const 1280) (f64.const 0.5))))
    (call $put_fixed10 (f64.mul (f64.const 3)
      (call $interpolate (i32.const 768) (i32.const 256) (i32.const 1536) (f64.const 0.5))))
    (call $put_fixed10 (f64.mul (f64.const 4)
      (call $interpolate (i32.const 1024) (i32.const 256) (i32.const 1792) (f64.const 1))))
    (call $flush))
)
