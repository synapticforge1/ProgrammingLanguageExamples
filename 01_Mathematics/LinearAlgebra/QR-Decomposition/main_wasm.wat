;; Rosetta Code: QR decomposition - https://rosettacode.org/wiki/QR_decomposition
;; Transliterated from main_py.py (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI for output; matrices are row-major f64 blocks in linear memory.
;; Numbers print as Python repr of round(x, 6): the value x * 10^6 is rounded to an integer and written as text (-0.0 shows as 0.0).
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout (bytes):
  ;;   0..7 iovec, 8..11 bytes written, 16..63 digit scratch
  ;;   1024 Q   2048 A (becomes R)   3072 H   4096 T1   5120 T2   6144 SUB (Householder block)
  ;;   7168 V   7296 COL   7424 QTB   7552 SOL   (each block holds at most 11 x 11 doubles)
  ;;   8192 x   8320 y   8448 the 3x3 matrix   16384 output buffer (flushed once)
  (global $out (mut i32) (i32.const 16384))

  ;; the 3x3 Wikipedia matrix 12 -51 4 / 6 167 -68 / -4 24 -41 as little-endian f64
  (data (i32.const 8448)
    "\00\00\00\00\00\00\28\40"
    "\00\00\00\00\00\80\49\c0"
    "\00\00\00\00\00\00\10\40"
    "\00\00\00\00\00\00\18\40"
    "\00\00\00\00\00\e0\64\40"
    "\00\00\00\00\00\00\51\c0"
    "\00\00\00\00\00\00\10\c0"
    "\00\00\00\00\00\00\38\40"
    "\00\00\00\00\00\80\44\c0")
  ;; x = 0 1 2 3 4 5 6 7 8 9 10
  (data (i32.const 8192)
    "\00\00\00\00\00\00\00\00"
    "\00\00\00\00\00\00\f0\3f"
    "\00\00\00\00\00\00\00\40"
    "\00\00\00\00\00\00\08\40"
    "\00\00\00\00\00\00\10\40"
    "\00\00\00\00\00\00\14\40"
    "\00\00\00\00\00\00\18\40"
    "\00\00\00\00\00\00\1c\40"
    "\00\00\00\00\00\00\20\40"
    "\00\00\00\00\00\00\22\40"
    "\00\00\00\00\00\00\24\40")
  ;; y = 1 6 17 34 57 86 121 162 209 262 321
  (data (i32.const 8320)
    "\00\00\00\00\00\00\f0\3f"
    "\00\00\00\00\00\00\18\40"
    "\00\00\00\00\00\00\31\40"
    "\00\00\00\00\00\00\41\40"
    "\00\00\00\00\00\80\4c\40"
    "\00\00\00\00\00\80\55\40"
    "\00\00\00\00\00\40\5e\40"
    "\00\00\00\00\00\40\64\40"
    "\00\00\00\00\00\20\6a\40"
    "\00\00\00\00\00\60\70\40"
    "\00\00\00\00\00\10\74\40")
  (data (i32.const 12288) "q:\0a")
  (data (i32.const 12296) "r:\0a")
  (data (i32.const 12304) "\0apolyfit:\0a")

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

  ;; unsigned decimal
  (func $put_u64 (param $v i64) (local $p i32)
    (local.set $p (i32.const 64))
    (loop $digits
      (local.set $p (i32.sub (local.get $p) (i32.const 1)))
      (i32.store8 (local.get $p)
        (i32.add (i32.const 48) (i32.wrap_i64 (i64.rem_u (local.get $v) (i64.const 10)))))
      (local.set $v (i64.div_u (local.get $v) (i64.const 10)))
      (br_if $digits (i64.ne (local.get $v) (i64.const 0))))
    (loop $emit
      (call $putc (i32.load8_u (local.get $p)))
      (local.set $p (i32.add (local.get $p) (i32.const 1)))
      (br_if $emit (i32.lt_u (local.get $p) (i32.const 64)))))

  ;; Python repr of round(x, 6)
  (func $put_f6 (param $x f64) (local $s i64) (local $u i64) (local $f i64) (local $keep i32) (local $i i32)
    (local.set $s (i64.trunc_f64_s (f64.nearest (f64.mul (local.get $x) (f64.const 1000000)))))
    (local.set $u (local.get $s))
    (if (i64.lt_s (local.get $s) (i64.const 0))
      (then
        (call $putc (i32.const 45))
        (local.set $u (i64.sub (i64.const 0) (local.get $s)))))
    (call $put_u64 (i64.div_u (local.get $u) (i64.const 1000000)))
    (call $putc (i32.const 46))
    (local.set $f (i64.rem_u (local.get $u) (i64.const 1000000)))
    ;; six digits of the fraction into 16..21, most significant first
    (local.set $i (i32.const 5))
    (loop $d
      (i32.store8 (i32.add (i32.const 16) (local.get $i))
        (i32.add (i32.const 48) (i32.wrap_i64 (i64.rem_u (local.get $f) (i64.const 10)))))
      (local.set $f (i64.div_u (local.get $f) (i64.const 10)))
      (local.set $i (i32.sub (local.get $i) (i32.const 1)))
      (br_if $d (i32.ge_s (local.get $i) (i32.const 0))))
    (local.set $keep (i32.const 6))
    (block $trimmed
      (loop $trim
        (br_if $trimmed (i32.le_s (local.get $keep) (i32.const 1)))
        (br_if $trimmed (i32.ne (i32.load8_u (i32.add (i32.const 15) (local.get $keep))) (i32.const 48)))
        (local.set $keep (i32.sub (local.get $keep) (i32.const 1)))
        (br $trim)))
    (call $put_str (i32.const 16) (local.get $keep)))

  (func $flush
    (i32.store (i32.const 0) (i32.const 16384))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 16384)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 16384)))

  ;; ---- matrix helpers ----
  ;; address of element (i, j) of a matrix with `cols` columns at `base`
  (func $ad (param $base i32) (param $i i32) (param $cols i32) (param $j i32) (result i32)
    (i32.add (local.get $base)
      (i32.shl (i32.add (i32.mul (local.get $i) (local.get $cols)) (local.get $j)) (i32.const 3))))

  (func $eye (param $p i32) (param $n i32) (local $i i32) (local $j i32)
    (local.set $i (i32.const 0))
    (block $di
      (loop $li
        (br_if $di (i32.ge_s (local.get $i) (local.get $n)))
        (local.set $j (i32.const 0))
        (block $dj
          (loop $lj
            (br_if $dj (i32.ge_s (local.get $j) (local.get $n)))
            (f64.store (call $ad (local.get $p) (local.get $i) (local.get $n) (local.get $j))
              (select (f64.const 1) (f64.const 0) (i32.eq (local.get $i) (local.get $j))))
            (local.set $j (i32.add (local.get $j) (i32.const 1)))
            (br $lj)))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $li))))

  (func $copy (param $dst i32) (param $src i32) (param $count i32) (local $i i32)
    (block $done
      (loop $next
        (br_if $done (i32.ge_s (local.get $i) (local.get $count)))
        (f64.store (i32.add (local.get $dst) (i32.shl (local.get $i) (i32.const 3)))
          (f64.load (i32.add (local.get $src) (i32.shl (local.get $i) (i32.const 3)))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next))))

  ;; c (m x n) = a (m x k) * b (k x n)
  (func $matmul (param $a i32) (param $b i32) (param $c i32) (param $m i32) (param $k i32) (param $n i32)
    (local $i i32) (local $j i32) (local $l i32) (local $acc f64)
    (local.set $i (i32.const 0))
    (block $di
      (loop $li
        (br_if $di (i32.ge_s (local.get $i) (local.get $m)))
        (local.set $j (i32.const 0))
        (block $dj
          (loop $lj
            (br_if $dj (i32.ge_s (local.get $j) (local.get $n)))
            (local.set $acc (f64.const 0))
            (local.set $l (i32.const 0))
            (block $dl
              (loop $ll
                (br_if $dl (i32.ge_s (local.get $l) (local.get $k)))
                (local.set $acc (f64.add (local.get $acc)
                  (f64.mul
                    (f64.load (call $ad (local.get $a) (local.get $i) (local.get $k) (local.get $l)))
                    (f64.load (call $ad (local.get $b) (local.get $l) (local.get $n) (local.get $j))))))
                (local.set $l (i32.add (local.get $l) (i32.const 1)))
                (br $ll)))
            (f64.store (call $ad (local.get $c) (local.get $i) (local.get $n) (local.get $j)) (local.get $acc))
            (local.set $j (i32.add (local.get $j) (i32.const 1)))
            (br $lj)))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $li))))

  ;; out (len x len) = I - 2/(v^T v) v v^T, with v = col / (col0 + sign(col0) |col|) and v0 = 1
  (func $householder (param $col i32) (param $len i32) (param $out i32)
    (local $s f64) (local $d f64) (local $vv f64) (local $beta f64) (local $x f64) (local $i i32) (local $j i32)
    (block $d1
      (loop $l1
        (br_if $d1 (i32.ge_s (local.get $i) (local.get $len)))
        (local.set $x (f64.load (i32.add (local.get $col) (i32.shl (local.get $i) (i32.const 3)))))
        (local.set $s (f64.add (local.get $s) (f64.mul (local.get $x) (local.get $x))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $l1)))
    (local.set $x (f64.load (local.get $col)))
    (local.set $d (f64.add (local.get $x)
      (select (f64.sqrt (local.get $s)) (f64.neg (f64.sqrt (local.get $s))) (f64.ge (local.get $x) (f64.const 0)))))
    (local.set $i (i32.const 0))
    (block $d2
      (loop $l2
        (br_if $d2 (i32.ge_s (local.get $i) (local.get $len)))
        (f64.store (i32.add (i32.const 7168) (i32.shl (local.get $i) (i32.const 3)))
          (f64.div (f64.load (i32.add (local.get $col) (i32.shl (local.get $i) (i32.const 3)))) (local.get $d)))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $l2)))
    (f64.store (i32.const 7168) (f64.const 1))
    (local.set $i (i32.const 0))
    (block $d3
      (loop $l3
        (br_if $d3 (i32.ge_s (local.get $i) (local.get $len)))
        (local.set $x (f64.load (i32.add (i32.const 7168) (i32.shl (local.get $i) (i32.const 3)))))
        (local.set $vv (f64.add (local.get $vv) (f64.mul (local.get $x) (local.get $x))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $l3)))
    (local.set $beta (f64.div (f64.const 2) (local.get $vv)))
    (local.set $i (i32.const 0))
    (block $d4
      (loop $l4
        (br_if $d4 (i32.ge_s (local.get $i) (local.get $len)))
        (local.set $j (i32.const 0))
        (block $d5
          (loop $l5
            (br_if $d5 (i32.ge_s (local.get $j) (local.get $len)))
            (f64.store (call $ad (local.get $out) (local.get $i) (local.get $len) (local.get $j))
              (f64.sub
                (select (f64.const 1) (f64.const 0) (i32.eq (local.get $i) (local.get $j)))
                (f64.mul
                  (f64.mul (local.get $beta) (f64.load (i32.add (i32.const 7168) (i32.shl (local.get $i) (i32.const 3)))))
                  (f64.load (i32.add (i32.const 7168) (i32.shl (local.get $j) (i32.const 3)))))))
            (local.set $j (i32.add (local.get $j) (i32.const 1)))
            (br $l5)))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $l4))))

  ;; Q (m x m) at 1024; a (m x n) becomes R
  (func $qr (param $a i32) (param $m i32) (param $n i32)
    (local $iters i32) (local $i i32) (local $k i32) (local $r i32) (local $c i32) (local $len i32)
    (call $eye (i32.const 1024) (local.get $m))
    (local.set $iters (i32.sub (local.get $n) (i32.eq (local.get $m) (local.get $n))))
    (local.set $i (i32.const 0))
    (block $di
      (loop $li
        (br_if $di (i32.ge_s (local.get $i) (local.get $iters)))
        (local.set $len (i32.sub (local.get $m) (local.get $i)))
        (local.set $k (i32.const 0))
        (block $dk
          (loop $lk
            (br_if $dk (i32.ge_s (local.get $k) (local.get $len)))
            (f64.store (i32.add (i32.const 7296) (i32.shl (local.get $k) (i32.const 3)))
              (f64.load (call $ad (local.get $a) (i32.add (local.get $i) (local.get $k)) (local.get $n) (local.get $i))))
            (local.set $k (i32.add (local.get $k) (i32.const 1)))
            (br $lk)))
        (call $householder (i32.const 7296) (local.get $len) (i32.const 6144))
        (call $eye (i32.const 3072) (local.get $m))
        (local.set $r (i32.const 0))
        (block $dr
          (loop $lr
            (br_if $dr (i32.ge_s (local.get $r) (local.get $len)))
            (local.set $c (i32.const 0))
            (block $dc
              (loop $lc
                (br_if $dc (i32.ge_s (local.get $c) (local.get $len)))
                (f64.store
                  (call $ad (i32.const 3072) (i32.add (local.get $i) (local.get $r)) (local.get $m) (i32.add (local.get $i) (local.get $c)))
                  (f64.load (call $ad (i32.const 6144) (local.get $r) (local.get $len) (local.get $c))))
                (local.set $c (i32.add (local.get $c) (i32.const 1)))
                (br $lc)))
            (local.set $r (i32.add (local.get $r) (i32.const 1)))
            (br $lr)))
        (call $matmul (i32.const 1024) (i32.const 3072) (i32.const 4096) (local.get $m) (local.get $m) (local.get $m))
        (call $copy (i32.const 1024) (i32.const 4096) (i32.mul (local.get $m) (local.get $m)))
        (call $matmul (i32.const 3072) (local.get $a) (i32.const 5120) (local.get $m) (local.get $m) (local.get $n))
        (call $copy (local.get $a) (i32.const 5120) (i32.mul (local.get $m) (local.get $n)))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $li))))

  (func $show_mat (param $p i32) (param $rows i32) (param $cols i32) (local $i i32) (local $j i32)
    (block $di
      (loop $li
        (br_if $di (i32.ge_s (local.get $i) (local.get $rows)))
        (call $putc (i32.const 91)) ;; [
        (local.set $j (i32.const 0))
        (block $dj
          (loop $lj
            (br_if $dj (i32.ge_s (local.get $j) (local.get $cols)))
            (if (i32.gt_s (local.get $j) (i32.const 0))
              (then (call $putc (i32.const 32))))
            (call $put_f6 (f64.load (call $ad (local.get $p) (local.get $i) (local.get $cols) (local.get $j))))
            (local.set $j (i32.add (local.get $j) (i32.const 1)))
            (br $lj)))
        (call $putc (i32.const 93)) ;; ]
        (call $putc (i32.const 10))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $li))))

  ;; task 2: Vandermonde matrix of x (11 x 3) at 2048, QR, Q^T y, back substitution into SOL (7552)
  (func $polyfit (local $i i32) (local $j i32) (local $k i32) (local $p f64) (local $s f64) (local $x f64)
    (block $di
      (loop $li
        (br_if $di (i32.ge_s (local.get $i) (i32.const 11)))
        (local.set $x (f64.load (i32.add (i32.const 8192) (i32.shl (local.get $i) (i32.const 3)))))
        (local.set $p (f64.const 1))
        (local.set $j (i32.const 0))
        (block $dj
          (loop $lj
            (br_if $dj (i32.ge_s (local.get $j) (i32.const 3)))
            (f64.store (call $ad (i32.const 2048) (local.get $i) (i32.const 3) (local.get $j)) (local.get $p))
            (local.set $p (f64.mul (local.get $p) (local.get $x)))
            (local.set $j (i32.add (local.get $j) (i32.const 1)))
            (br $lj)))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $li)))
    (call $qr (i32.const 2048) (i32.const 11) (i32.const 3))
    ;; qtb[i] = sum_k Q[k][i] * y[k]
    (local.set $i (i32.const 0))
    (block $dq
      (loop $lq
        (br_if $dq (i32.ge_s (local.get $i) (i32.const 3)))
        (local.set $s (f64.const 0))
        (local.set $k (i32.const 0))
        (block $dk
          (loop $lk
            (br_if $dk (i32.ge_s (local.get $k) (i32.const 11)))
            (local.set $s (f64.add (local.get $s)
              (f64.mul
                (f64.load (call $ad (i32.const 1024) (local.get $k) (i32.const 11) (local.get $i)))
                (f64.load (i32.add (i32.const 8320) (i32.shl (local.get $k) (i32.const 3)))))))
            (local.set $k (i32.add (local.get $k) (i32.const 1)))
            (br $lk)))
        (f64.store (i32.add (i32.const 7424) (i32.shl (local.get $i) (i32.const 3))) (local.get $s))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $lq)))
    ;; back substitution on the upper 3 x 3 part of R
    (local.set $i (i32.const 2))
    (block $db
      (loop $lb
        (br_if $db (i32.lt_s (local.get $i) (i32.const 0)))
        (local.set $s (f64.const 0))
        (local.set $j (i32.add (local.get $i) (i32.const 1)))
        (block $dj2
          (loop $lj2
            (br_if $dj2 (i32.ge_s (local.get $j) (i32.const 3)))
            (local.set $s (f64.add (local.get $s)
              (f64.mul
                (f64.load (call $ad (i32.const 2048) (local.get $i) (i32.const 3) (local.get $j)))
                (f64.load (i32.add (i32.const 7552) (i32.shl (local.get $j) (i32.const 3)))))))
            (local.set $j (i32.add (local.get $j) (i32.const 1)))
            (br $lj2)))
        (f64.store (i32.add (i32.const 7552) (i32.shl (local.get $i) (i32.const 3)))
          (f64.div
            (f64.sub (f64.load (i32.add (i32.const 7424) (i32.shl (local.get $i) (i32.const 3)))) (local.get $s))
            (f64.load (call $ad (i32.const 2048) (local.get $i) (i32.const 3) (local.get $i)))))
        (local.set $i (i32.sub (local.get $i) (i32.const 1)))
        (br $lb))))

  (func $main (export "_start")
    (call $put_str (i32.const 12288) (i32.const 3))
    (call $copy (i32.const 2048) (i32.const 8448) (i32.const 9))
    (call $qr (i32.const 2048) (i32.const 3) (i32.const 3))
    (call $show_mat (i32.const 1024) (i32.const 3) (i32.const 3))
    (call $put_str (i32.const 12296) (i32.const 3))
    (call $show_mat (i32.const 2048) (i32.const 3) (i32.const 3))
    (call $polyfit)
    (call $put_str (i32.const 12304) (i32.const 10))
    (call $show_mat (i32.const 7552) (i32.const 1) (i32.const 3))
    (call $flush))
)
