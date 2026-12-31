;; Rosetta Code: Bézier curves/Intersections - https://rosettacode.org/wiki/B%C3%A9zier_curves/Intersections
;; Transliterated from main_c.c (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI for output. Run: wasmtime run main_wasm.wat  (or wat2wasm first)
;; Both curves are flattened adaptively (symmetric power basis), then the line segments are intersected.
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout (a curve is 6 f64: x.c0 x.c1 x.c2 y.c0 y.c1 y.c2):
  ;;   0..7 iovec  8..11 bytes written  16..63 int->text scratch
  ;;   1024 curve P   1088 curve Q   1152 found xs (10 f64)   1280 found ys (10 f64)
  ;;   8192.. output buffer   16384.. stack for the portions of each recursion step (96 bytes a step)
  (global $out (mut i32) (i32.const 8192))
  (global $sp (mut i32) (i32.const 16384))
  (global $n (mut i32) (i32.const 0))
  (global $hx (mut f64) (f64.const 0))
  (global $hy (mut f64) (f64.const 0))
  (global $P i32 (i32.const 1024))
  (global $Q i32 (i32.const 1088))
  (global $xs i32 (i32.const 1152))
  (global $ys i32 (i32.const 1280))

  ;; ---- output helpers ----
  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  (func $put_int (param $v i32) (local $p i32)
    (local.set $p (i32.const 64))
    (loop $digits
      (local.set $p (i32.sub (local.get $p) (i32.const 1)))
      (i32.store8 (local.get $p)
        (i32.add (i32.const 48) (i32.rem_u (local.get $v) (i32.const 10))))
      (local.set $v (i32.div_u (local.get $v) (i32.const 10)))
      (br_if $digits (i32.ne (local.get $v) (i32.const 0))))
    (loop $emit
      (call $putc (i32.load8_u (local.get $p)))
      (local.set $p (i32.add (local.get $p) (i32.const 1)))
      (br_if $emit (i32.lt_u (local.get $p) (i32.const 64)))))

  (func $flush
    (i32.store (i32.const 0) (i32.const 8192))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 8192)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 8192)))

  ;; six decimals by hand: WASI has no float formatting (the values are far from a rounding tie)
  (func $put_f6 (param $v f64)
    (local $n i64) (local $frac i32) (local $d i32)
    (local.set $n (i64.trunc_f64_s
      (f64.add (f64.mul (f64.abs (local.get $v)) (f64.const 1000000)) (f64.const 0.5))))
    (if (i32.and (f64.lt (local.get $v) (f64.const 0)) (i64.ne (local.get $n) (i64.const 0)))
      (then (call $putc (i32.const 45))))
    (call $put_int (i32.wrap_i64 (i64.div_u (local.get $n) (i64.const 1000000))))
    (call $putc (i32.const 46))
    (local.set $frac (i32.wrap_i64 (i64.rem_u (local.get $n) (i64.const 1000000))))
    (local.set $d (i32.const 100000))
    (loop $dig
      (call $putc (i32.add (i32.const 48)
        (i32.rem_u (i32.div_u (local.get $frac) (local.get $d)) (i32.const 10))))
      (local.set $d (i32.div_u (local.get $d) (i32.const 10)))
      (br_if $dig (i32.ne (local.get $d) (i32.const 0)))))

  ;; ---- the algorithm ----
  ;; Bernstein (b0, b1, b2) to s-power, stored at $dst
  (func $bern (param $dst i32) (param $b0 f64) (param $b1 f64) (param $b2 f64)
    (f64.store (local.get $dst) (local.get $b0))
    (f64.store offset=8 (local.get $dst)
      (f64.sub (f64.sub (f64.mul (f64.const 2) (local.get $b1)) (local.get $b0)) (local.get $b2)))
    (f64.store offset=16 (local.get $dst) (local.get $b2)))

  ;; the [t0,t1] portion of one spline
  (func $splport (param $src i32) (param $t0 f64) (param $t1 f64) (param $dst i32)
    (local $c0 f64) (local $c1 f64) (local $c2 f64)
    (local $t0t0 f64) (local $t0t1 f64) (local $t1t1 f64) (local $c2p1m0 f64)
    (local.set $c0 (f64.load (local.get $src)))
    (local.set $c1 (f64.load offset=8 (local.get $src)))
    (local.set $c2 (f64.load offset=16 (local.get $src)))
    (local.set $t0t0 (f64.mul (local.get $t0) (local.get $t0)))
    (local.set $t0t1 (f64.mul (local.get $t0) (local.get $t1)))
    (local.set $t1t1 (f64.mul (local.get $t1) (local.get $t1)))
    (local.set $c2p1m0 (f64.sub (f64.add (local.get $c2) (local.get $c1)) (local.get $c0)))
    ;; c0 + (c2p1m0 * t0) - (c1 * t0t0)
    (f64.store (local.get $dst)
      (f64.sub (f64.add (local.get $c0) (f64.mul (local.get $c2p1m0) (local.get $t0)))
               (f64.mul (local.get $c1) (local.get $t0t0))))
    ;; (c1 * t1t1) - (2 * c1 * t0t1) + (c1 * t0t0)
    (f64.store offset=8 (local.get $dst)
      (f64.add (f64.sub (f64.mul (local.get $c1) (local.get $t1t1))
                        (f64.mul (f64.mul (f64.const 2) (local.get $c1)) (local.get $t0t1)))
               (f64.mul (local.get $c1) (local.get $t0t0))))
    ;; c0 + (c2p1m0 * t1) - (c1 * t1t1)
    (f64.store offset=16 (local.get $dst)
      (f64.sub (f64.add (local.get $c0) (f64.mul (local.get $c2p1m0) (local.get $t1)))
               (f64.mul (local.get $c1) (local.get $t1t1)))))

  (func $portion (param $src i32) (param $t0 f64) (param $t1 f64) (param $dst i32)
    (call $splport (local.get $src) (local.get $t0) (local.get $t1) (local.get $dst))
    (call $splport (i32.add (local.get $src) (i32.const 24)) (local.get $t0) (local.get $t1)
      (i32.add (local.get $dst) (i32.const 24))))

  (func $flat_enough (param $c i32) (param $tol f64) (result i32)
    (local $dx f64) (local $dy f64) (local $es f64) (local $ls f64)
    (local.set $dx (f64.sub (f64.load offset=16 (local.get $c)) (f64.load (local.get $c))))
    (local.set $dy (f64.sub (f64.load offset=40 (local.get $c)) (f64.load offset=24 (local.get $c))))
    (local.set $es (f64.mul (f64.const 0.125)
      (f64.add (f64.mul (f64.load offset=8 (local.get $c)) (f64.load offset=8 (local.get $c)))
               (f64.mul (f64.load offset=32 (local.get $c)) (f64.load offset=32 (local.get $c))))))
    (local.set $ls (f64.add (f64.mul (local.get $dx) (local.get $dx)) (f64.mul (local.get $dy) (local.get $dy))))
    (f64.le (local.get $es) (f64.mul (f64.mul (local.get $ls) (local.get $tol)) (local.get $tol))))

  ;; 1 and the point in $hx, $hy when the two segments intersect
  (func $segint (param $ax0 f64) (param $ax1 f64) (param $ay0 f64) (param $ay1 f64)
                (param $bx0 f64) (param $bx1 f64) (param $by0 f64) (param $by1 f64) (result i32)
    (local $anumer f64) (local $bnumer f64) (local $denom f64) (local $ta f64) (local $tb f64)
    ;; (bx1 - bx0) * ay0 - (by1 - by0) * ax0 + bx0 * by1 - bx1 * by0
    (local.set $anumer
      (f64.sub
        (f64.add
          (f64.sub (f64.mul (f64.sub (local.get $bx1) (local.get $bx0)) (local.get $ay0))
                   (f64.mul (f64.sub (local.get $by1) (local.get $by0)) (local.get $ax0)))
          (f64.mul (local.get $bx0) (local.get $by1)))
        (f64.mul (local.get $bx1) (local.get $by0))))
    ;; -((ax1 - ax0) * by0 - (ay1 - ay0) * bx0 + ax0 * ay1 - ax1 * ay0)
    (local.set $bnumer
      (f64.neg
        (f64.sub
          (f64.add
            (f64.sub (f64.mul (f64.sub (local.get $ax1) (local.get $ax0)) (local.get $by0))
                     (f64.mul (f64.sub (local.get $ay1) (local.get $ay0)) (local.get $bx0)))
            (f64.mul (local.get $ax0) (local.get $ay1)))
          (f64.mul (local.get $ax1) (local.get $ay0)))))
    (local.set $denom
      (f64.sub (f64.mul (f64.sub (local.get $ax1) (local.get $ax0)) (f64.sub (local.get $by1) (local.get $by0)))
               (f64.mul (f64.sub (local.get $ay1) (local.get $ay0)) (f64.sub (local.get $bx1) (local.get $bx0)))))
    (local.set $ta (f64.div (local.get $anumer) (local.get $denom)))
    (local.set $tb (f64.div (local.get $bnumer) (local.get $denom)))
    (if (i32.and
          (i32.and (f64.le (f64.const 0) (local.get $ta)) (f64.le (local.get $ta) (f64.const 1)))
          (i32.and (f64.le (f64.const 0) (local.get $tb)) (f64.le (local.get $tb) (f64.const 1))))
      (then
        (global.set $hx (f64.add (f64.mul (f64.sub (f64.const 1) (local.get $ta)) (local.get $ax0))
                                 (f64.mul (local.get $ta) (local.get $ax1))))
        (global.set $hy (f64.add (f64.mul (f64.sub (f64.const 1) (local.get $ta)) (local.get $ay0))
                                 (f64.mul (local.get $ta) (local.get $ay1))))
        (return (i32.const 1))))
    (i32.const 0))

  (func $too_close (param $x f64) (param $y f64) (param $spacing f64) (result i32)
    (local $i i32)
    (loop $next
      (if (i32.lt_u (local.get $i) (global.get $n))
        (then
          (if (i32.and
                (f64.lt (f64.abs (f64.sub (local.get $x)
                  (f64.load (i32.add (global.get $xs) (i32.shl (local.get $i) (i32.const 3))))))
                  (local.get $spacing))
                (f64.lt (f64.abs (f64.sub (local.get $y)
                  (f64.load (i32.add (global.get $ys) (i32.shl (local.get $i) (i32.const 3))))))
                  (local.get $spacing)))
            (then (return (i32.const 1))))
          (local.set $i (i32.add (local.get $i) (i32.const 1)))
          (br $next))))
    (i32.const 0))

  (func $recursion (param $tp0 f64) (param $tp1 f64) (param $tq0 f64) (param $tq1 f64)
    (local $f i32) (local $fq i32) (local $tph f64) (local $tqh f64)
    (local $tol f64) (local $spacing f64)
    (local.set $tol (f64.const 0.001))
    (local.set $spacing (f64.const 0.000001))
    (if (i32.eq (global.get $n) (i32.const 10)) (then (return)))
    (local.set $f (global.get $sp))
    (local.set $fq (i32.add (local.get $f) (i32.const 48)))
    (global.set $sp (i32.add (local.get $f) (i32.const 96)))
    (call $portion (global.get $P) (local.get $tp0) (local.get $tp1) (local.get $f))
    (call $portion (global.get $Q) (local.get $tq0) (local.get $tq1) (local.get $fq))
    (if (i32.eqz (call $flat_enough (local.get $f) (local.get $tol)))
      (then
        (local.set $tph (f64.add (f64.mul (f64.const 0.5) (local.get $tp0)) (f64.mul (f64.const 0.5) (local.get $tp1))))
        (if (i32.eqz (call $flat_enough (local.get $fq) (local.get $tol)))
          (then
            (local.set $tqh (f64.add (f64.mul (f64.const 0.5) (local.get $tq0)) (f64.mul (f64.const 0.5) (local.get $tq1))))
            (call $recursion (local.get $tp0) (local.get $tph) (local.get $tq0) (local.get $tqh))
            (call $recursion (local.get $tp0) (local.get $tph) (local.get $tqh) (local.get $tq1))
            (call $recursion (local.get $tph) (local.get $tp1) (local.get $tq0) (local.get $tqh))
            (call $recursion (local.get $tph) (local.get $tp1) (local.get $tqh) (local.get $tq1)))
          (else
            (call $recursion (local.get $tp0) (local.get $tph) (local.get $tq0) (local.get $tq1))
            (call $recursion (local.get $tph) (local.get $tp1) (local.get $tq0) (local.get $tq1)))))
      (else
        (if (i32.eqz (call $flat_enough (local.get $fq) (local.get $tol)))
          (then
            (local.set $tqh (f64.add (f64.mul (f64.const 0.5) (local.get $tq0)) (f64.mul (f64.const 0.5) (local.get $tq1))))
            (call $recursion (local.get $tp0) (local.get $tp1) (local.get $tq0) (local.get $tqh))
            (call $recursion (local.get $tp0) (local.get $tp1) (local.get $tqh) (local.get $tq1)))
          (else
            (if (call $segint
                  (f64.load (local.get $f)) (f64.load offset=16 (local.get $f))
                  (f64.load offset=24 (local.get $f)) (f64.load offset=40 (local.get $f))
                  (f64.load (local.get $fq)) (f64.load offset=16 (local.get $fq))
                  (f64.load offset=24 (local.get $fq)) (f64.load offset=40 (local.get $fq)))
              (then
                (if (i32.eqz (call $too_close (global.get $hx) (global.get $hy) (local.get $spacing)))
                  (then
                    (f64.store (i32.add (global.get $xs) (i32.shl (global.get $n) (i32.const 3))) (global.get $hx))
                    (f64.store (i32.add (global.get $ys) (i32.shl (global.get $n) (i32.const 3))) (global.get $hy))
                    (global.set $n (i32.add (global.get $n) (i32.const 1)))))))))))
    (global.set $sp (local.get $f)))

  (func (export "_start") (local $i i32)
    ;; P = ((-1, 0, 1), (0, 10, 0)), Q = ((2, -8, 2), (1, 2, 3)) as Bernstein points
    (call $bern (global.get $P) (f64.const -1) (f64.const 0) (f64.const 1))
    (call $bern (i32.add (global.get $P) (i32.const 24)) (f64.const 0) (f64.const 10) (f64.const 0))
    (call $bern (global.get $Q) (f64.const 2) (f64.const -8) (f64.const 2))
    (call $bern (i32.add (global.get $Q) (i32.const 24)) (f64.const 1) (f64.const 2) (f64.const 3))
    (call $recursion (f64.const 0) (f64.const 1) (f64.const 0) (f64.const 1))
    (loop $show
      (if (i32.lt_u (local.get $i) (global.get $n))
        (then
          (call $putc (i32.const 40))
          (call $put_f6 (f64.load (i32.add (global.get $xs) (i32.shl (local.get $i) (i32.const 3)))))
          (call $putc (i32.const 44))
          (call $putc (i32.const 32))
          (call $put_f6 (f64.load (i32.add (global.get $ys) (i32.shl (local.get $i) (i32.const 3)))))
          (call $putc (i32.const 41))
          (call $putc (i32.const 10))
          (local.set $i (i32.add (local.get $i) (i32.const 1)))
          (br $show))))
    (call $flush)))
