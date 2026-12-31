;; Rosetta Code: Singular value decomposition - https://rosettacode.org/wiki/Singular_value_decomposition
;; Transliterated from main_v.v (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; One-sided Jacobi method, needs m >= n; every matrix is an f64 array in linear memory with row stride 4. Convention shared by every language:
;; singular values descending, and the first component of each column of U larger than 1e-9 in size is positive (the same column of V flips with it).
;; Every value prints rounded to 14 significant digits (D74): the value is scaled by a power of ten (exact) to 14 digits before the point, rounded half to even,
;; and the digits are written with the decimal point put back and trailing zeros dropped (at least "d.0").
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7   iovec for fd_write      8..11  bytes written       64..155  constant strings
  ;;   1024..1037 digit buffer        4096..8191 output buffer (flushed once at the end)
  ;;   f64 arrays of 16 (row stride 4): A 8192, W 8320, V 8448, UU 8576, U 8704, VT 8832; SG 8960 and SIGMA 9000 (4 values); ORDER 9040 (4 i32)
  (data (i32.const 64) "A (")                                      ;; 64, 3
  (data (i32.const 67) " x ")                                      ;; 67, 3
  (data (i32.const 70) "):\0a")                                    ;; 70, 3
  (data (i32.const 73) "\0aU Factor:\0a")                          ;; 73, 11
  (data (i32.const 84) "\0aSingular Values:\0a")                   ;; 84, 18
  (data (i32.const 102) "\0aVT Factor:\0a")                        ;; 102, 12
  (data (i32.const 114) "\0aU * Sigma * VT reproduces A: ")        ;; 114, 30
  (data (i32.const 144) "yes\0a")                                  ;; 144, 4
  (data (i32.const 148) "no\0a")                                   ;; 148, 3
  (data (i32.const 151) ", ")                                      ;; 151, 2
  (data (i32.const 153) "[")                                       ;; 153, 1
  (data (i32.const 154) "]\0a")                                    ;; 154, 2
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

  ;; ---- matrix access: element (i, j) of the array at $base ----
  (func $get (param $base i32) (param $i i32) (param $j i32) (result f64)
    (f64.load (i32.add (local.get $base)
      (i32.shl (i32.add (i32.shl (local.get $i) (i32.const 2)) (local.get $j)) (i32.const 3)))))

  (func $set (param $base i32) (param $i i32) (param $j i32) (param $v f64)
    (f64.store (i32.add (local.get $base)
      (i32.shl (i32.add (i32.shl (local.get $i) (i32.const 2)) (local.get $j)) (i32.const 3)))
      (local.get $v)))

  ;; ---- printing one value: 14 significant digits, ties to even, ".0" on a whole number ----
  (func $put_f64 (param $x f64)
    (local $a f64) (local $s f64) (local $v f64) (local $nf f64) (local $d f64) (local $big i64)
    (local $k i32) (local $ip i32) (local $i i32) (local $tlen i32)
    (if (f64.eq (local.get $x) (f64.const 0))
      (then (call $putc (i32.const 48)) (call $putc (i32.const 46)) (call $putc (i32.const 48)) (return)))
    (if (f64.lt (local.get $x) (f64.const 0)) (then (call $putc (i32.const 45))))
    (local.set $a (f64.abs (local.get $x)))
    (local.set $s (f64.const 1))
    (block $d1 (loop $l1
      (br_if $d1 (f64.ge (f64.mul (local.get $a) (local.get $s)) (f64.const 1e13)))
      (local.set $s (f64.mul (local.get $s) (f64.const 10)))
      (local.set $k (i32.add (local.get $k) (i32.const 1)))
      (br $l1)))
    (block $d2 (loop $l2
      (br_if $d2 (f64.lt (f64.mul (local.get $a) (local.get $s)) (f64.const 1e14)))
      (local.set $s (f64.div (local.get $s) (f64.const 10)))
      (local.set $k (i32.sub (local.get $k) (i32.const 1)))
      (br $l2)))
    (local.set $v (f64.mul (local.get $a) (local.get $s)))
    (local.set $nf (f64.floor (local.get $v)))
    (local.set $d (f64.sub (local.get $v) (local.get $nf)))
    (if (i32.or
          (f64.gt (local.get $d) (f64.const 0.5))
          (i32.and (f64.eq (local.get $d) (f64.const 0.5))
            (f64.eq (f64.sub (local.get $nf) (f64.mul (f64.const 2) (f64.floor (f64.mul (local.get $nf) (f64.const 0.5))))) (f64.const 1))))
      (then (local.set $nf (f64.add (local.get $nf) (f64.const 1)))))
    (local.set $big (i64.trunc_f64_s (local.get $nf)))
    (if (i64.eq (local.get $big) (i64.const 100000000000000))
      (then
        (local.set $big (i64.const 10000000000000))
        (local.set $k (i32.sub (local.get $k) (i32.const 1)))))
    (local.set $ip (i32.sub (i32.const 14) (local.get $k)))
    ;; the 14 digits into the buffer, last digit first
    (local.set $i (i32.const 13))
    (loop $dl
      (i32.store8 (i32.add (i32.const 1024) (local.get $i))
        (i32.add (i32.const 48) (i32.wrap_i64 (i64.rem_u (local.get $big) (i64.const 10)))))
      (local.set $big (i64.div_u (local.get $big) (i64.const 10)))
      (local.set $i (i32.sub (local.get $i) (i32.const 1)))
      (br_if $dl (i32.ge_s (local.get $i) (i32.const 0))))
    ;; length without trailing zeros (at least 1)
    (local.set $tlen (i32.const 14))
    (block $td (loop $tl
      (br_if $td (i32.le_s (local.get $tlen) (i32.const 1)))
      (br_if $td (i32.ne (i32.load8_u (i32.add (i32.const 1023) (local.get $tlen))) (i32.const 48)))
      (local.set $tlen (i32.sub (local.get $tlen) (i32.const 1)))
      (br $tl)))
    (if (i32.ge_s (local.get $ip) (i32.const 1))
      (then
        (local.set $i (i32.const 0))
        (block $e1 (loop $p1
          (br_if $e1 (i32.ge_s (local.get $i) (local.get $ip)))
          (call $putc (i32.load8_u (i32.add (i32.const 1024) (local.get $i))))
          (local.set $i (i32.add (local.get $i) (i32.const 1)))
          (br $p1)))
        (call $putc (i32.const 46))
        (if (i32.le_s (local.get $tlen) (local.get $ip))
          (then (call $putc (i32.const 48)))
          (else
            (local.set $i (local.get $ip))
            (block $e2 (loop $p2
              (br_if $e2 (i32.ge_s (local.get $i) (local.get $tlen)))
              (call $putc (i32.load8_u (i32.add (i32.const 1024) (local.get $i))))
              (local.set $i (i32.add (local.get $i) (i32.const 1)))
              (br $p2))))))
      (else
        (call $putc (i32.const 48))
        (call $putc (i32.const 46))
        (local.set $i (local.get $ip))
        (block $e3 (loop $p3
          (br_if $e3 (i32.ge_s (local.get $i) (i32.const 0)))
          (call $putc (i32.const 48))
          (local.set $i (i32.add (local.get $i) (i32.const 1)))
          (br $p3)))
        (local.set $i (i32.const 0))
        (block $e4 (loop $p4
          (br_if $e4 (i32.ge_s (local.get $i) (local.get $tlen)))
          (call $putc (i32.load8_u (i32.add (i32.const 1024) (local.get $i))))
          (local.set $i (i32.add (local.get $i) (i32.const 1)))
          (br $p4))))))

  ;; one row "[a, b]\n": row $r of the array at $base, $n values
  (func $put_row (param $base i32) (param $r i32) (param $n i32)
    (local $j i32)
    (call $puts (i32.const 153) (i32.const 1))
    (block $e (loop $l
      (br_if $e (i32.ge_s (local.get $j) (local.get $n)))
      (if (i32.gt_s (local.get $j) (i32.const 0)) (then (call $puts (i32.const 151) (i32.const 2))))
      (call $put_f64 (call $get (local.get $base) (local.get $r) (local.get $j)))
      (local.set $j (i32.add (local.get $j) (i32.const 1)))
      (br $l)))
    (call $puts (i32.const 154) (i32.const 2)))

  ;; ---- the SVD of the m x n matrix at A (8192): U (8704), SIGMA (9000, row 0), VT (8832) ----
  (func $svd (param $m i32) (param $n i32)
    (local $i i32) (local $j i32) (local $p i32) (local $q i32) (local $k i32) (local $sweep i32) (local $oj i32)
    (local $alpha f64) (local $beta f64) (local $gamma f64) (local $off f64) (local $ag f64)
    (local $zeta f64) (local $t f64) (local $c f64) (local $s f64) (local $wp f64) (local $wq f64)
    (local $norm f64) (local $first f64) (local $x f64)
    ;; w = a
    (local.set $i (i32.const 0))
    (block $e (loop $l
      (br_if $e (i32.ge_s (local.get $i) (local.get $m)))
      (local.set $j (i32.const 0))
      (block $e2 (loop $l2
        (br_if $e2 (i32.ge_s (local.get $j) (local.get $n)))
        (call $set (i32.const 8320) (local.get $i) (local.get $j) (call $get (i32.const 8192) (local.get $i) (local.get $j)))
        (local.set $j (i32.add (local.get $j) (i32.const 1)))
        (br $l2)))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br $l)))
    ;; v = identity
    (local.set $i (i32.const 0))
    (block $e (loop $l
      (br_if $e (i32.ge_s (local.get $i) (local.get $n)))
      (local.set $j (i32.const 0))
      (block $e2 (loop $l2
        (br_if $e2 (i32.ge_s (local.get $j) (local.get $n)))
        (call $set (i32.const 8448) (local.get $i) (local.get $j)
          (select (f64.const 1) (f64.const 0) (i32.eq (local.get $i) (local.get $j))))
        (local.set $j (i32.add (local.get $j) (i32.const 1)))
        (br $l2)))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br $l)))
    ;; sweeps
    (block $sdone (loop $sloop
      (br_if $sdone (i32.ge_s (local.get $sweep) (i32.const 100)))
      (local.set $off (f64.const 0))
      (local.set $p (i32.const 0))
      (block $pdone (loop $ploop
        (br_if $pdone (i32.ge_s (local.get $p) (i32.sub (local.get $n) (i32.const 1))))
        (local.set $q (i32.add (local.get $p) (i32.const 1)))
        (block $qdone (loop $qloop
          (br_if $qdone (i32.ge_s (local.get $q) (local.get $n)))
          (block $qcont
            (local.set $alpha (f64.const 0))
            (local.set $beta (f64.const 0))
            (local.set $gamma (f64.const 0))
            (local.set $i (i32.const 0))
            (block $ie (loop $il
              (br_if $ie (i32.ge_s (local.get $i) (local.get $m)))
              (local.set $wp (call $get (i32.const 8320) (local.get $i) (local.get $p)))
              (local.set $wq (call $get (i32.const 8320) (local.get $i) (local.get $q)))
              (local.set $alpha (f64.add (local.get $alpha) (f64.mul (local.get $wp) (local.get $wp))))
              (local.set $beta (f64.add (local.get $beta) (f64.mul (local.get $wq) (local.get $wq))))
              (local.set $gamma (f64.add (local.get $gamma) (f64.mul (local.get $wp) (local.get $wq))))
              (local.set $i (i32.add (local.get $i) (i32.const 1)))
              (br $il)))
            (local.set $ag (f64.abs (local.get $gamma)))
            (local.set $off (f64.max (local.get $off) (local.get $ag)))
            (br_if $qcont (i32.or
              (i32.or (f64.eq (local.get $alpha) (f64.const 0)) (f64.eq (local.get $beta) (f64.const 0)))
              (f64.le (local.get $ag) (f64.mul (f64.const 1e-14) (f64.sqrt (f64.mul (local.get $alpha) (local.get $beta)))))))
            (local.set $zeta (f64.div (f64.sub (local.get $beta) (local.get $alpha)) (f64.mul (f64.const 2) (local.get $gamma))))
            (local.set $t (f64.copysign
              (f64.div (f64.const 1) (f64.add (f64.abs (local.get $zeta))
                (f64.sqrt (f64.add (f64.const 1) (f64.mul (local.get $zeta) (local.get $zeta))))))
              (local.get $zeta)))
            (local.set $c (f64.div (f64.const 1) (f64.sqrt (f64.add (f64.const 1) (f64.mul (local.get $t) (local.get $t))))))
            (local.set $s (f64.mul (local.get $c) (local.get $t)))
            (local.set $i (i32.const 0))
            (block $re (loop $rl
              (br_if $re (i32.ge_s (local.get $i) (local.get $m)))
              (local.set $wp (call $get (i32.const 8320) (local.get $i) (local.get $p)))
              (local.set $wq (call $get (i32.const 8320) (local.get $i) (local.get $q)))
              (call $set (i32.const 8320) (local.get $i) (local.get $p)
                (f64.sub (f64.mul (local.get $c) (local.get $wp)) (f64.mul (local.get $s) (local.get $wq))))
              (call $set (i32.const 8320) (local.get $i) (local.get $q)
                (f64.add (f64.mul (local.get $s) (local.get $wp)) (f64.mul (local.get $c) (local.get $wq))))
              (local.set $i (i32.add (local.get $i) (i32.const 1)))
              (br $rl)))
            (local.set $i (i32.const 0))
            (block $ve (loop $vl
              (br_if $ve (i32.ge_s (local.get $i) (local.get $n)))
              (local.set $wp (call $get (i32.const 8448) (local.get $i) (local.get $p)))
              (local.set $wq (call $get (i32.const 8448) (local.get $i) (local.get $q)))
              (call $set (i32.const 8448) (local.get $i) (local.get $p)
                (f64.sub (f64.mul (local.get $c) (local.get $wp)) (f64.mul (local.get $s) (local.get $wq))))
              (call $set (i32.const 8448) (local.get $i) (local.get $q)
                (f64.add (f64.mul (local.get $s) (local.get $wp)) (f64.mul (local.get $c) (local.get $wq))))
              (local.set $i (i32.add (local.get $i) (i32.const 1)))
              (br $vl))))
          (local.set $q (i32.add (local.get $q) (i32.const 1)))
          (br $qloop)))
        (local.set $p (i32.add (local.get $p) (i32.const 1)))
        (br $ploop)))
      (br_if $sdone (f64.lt (local.get $off) (f64.const 1e-13)))
      (local.set $sweep (i32.add (local.get $sweep) (i32.const 1)))
      (br $sloop)))
    ;; singular values and the normalised columns
    (local.set $j (i32.const 0))
    (block $e (loop $l
      (br_if $e (i32.ge_s (local.get $j) (local.get $n)))
      (local.set $norm (f64.const 0))
      (local.set $i (i32.const 0))
      (block $e2 (loop $l2
        (br_if $e2 (i32.ge_s (local.get $i) (local.get $m)))
        (local.set $x (call $get (i32.const 8320) (local.get $i) (local.get $j)))
        (local.set $norm (f64.add (local.get $norm) (f64.mul (local.get $x) (local.get $x))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $l2)))
      (local.set $norm (f64.sqrt (local.get $norm)))
      (f64.store (i32.add (i32.const 8960) (i32.shl (local.get $j) (i32.const 3))) (local.get $norm))
      (local.set $i (i32.const 0))
      (block $e3 (loop $l3
        (br_if $e3 (i32.ge_s (local.get $i) (local.get $m)))
        (call $set (i32.const 8576) (local.get $i) (local.get $j)
          (select
            (f64.div (call $get (i32.const 8320) (local.get $i) (local.get $j)) (local.get $norm))
            (f64.const 0)
            (f64.gt (local.get $norm) (f64.const 0))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $l3)))
      (local.set $j (i32.add (local.get $j) (i32.const 1)))
      (br $l)))
    ;; order of the columns by singular value, descending (insertion sort, stable)
    (local.set $j (i32.const 0))
    (block $e (loop $l
      (br_if $e (i32.ge_s (local.get $j) (local.get $n)))
      (local.set $k (local.get $j))
      (block $ke (loop $kl
        (br_if $ke (i32.le_s (local.get $k) (i32.const 0)))
        (br_if $ke (i32.eqz (f64.lt
          (f64.load (i32.add (i32.const 8960)
            (i32.shl (i32.load (i32.add (i32.const 9040) (i32.shl (i32.sub (local.get $k) (i32.const 1)) (i32.const 2)))) (i32.const 3))))
          (f64.load (i32.add (i32.const 8960) (i32.shl (local.get $j) (i32.const 3)))))))
        (i32.store (i32.add (i32.const 9040) (i32.shl (local.get $k) (i32.const 2)))
          (i32.load (i32.add (i32.const 9040) (i32.shl (i32.sub (local.get $k) (i32.const 1)) (i32.const 2)))))
        (local.set $k (i32.sub (local.get $k) (i32.const 1)))
        (br $kl)))
      (i32.store (i32.add (i32.const 9040) (i32.shl (local.get $k) (i32.const 2))) (local.get $j))
      (local.set $j (i32.add (local.get $j) (i32.const 1)))
      (br $l)))
    ;; sorted U, SIGMA and VT
    (local.set $j (i32.const 0))
    (block $e (loop $l
      (br_if $e (i32.ge_s (local.get $j) (local.get $n)))
      (local.set $oj (i32.load (i32.add (i32.const 9040) (i32.shl (local.get $j) (i32.const 2)))))
      (f64.store (i32.add (i32.const 9000) (i32.shl (local.get $j) (i32.const 3)))
        (f64.load (i32.add (i32.const 8960) (i32.shl (local.get $oj) (i32.const 3)))))
      (local.set $i (i32.const 0))
      (block $e2 (loop $l2
        (br_if $e2 (i32.ge_s (local.get $i) (local.get $m)))
        (call $set (i32.const 8704) (local.get $i) (local.get $j) (call $get (i32.const 8576) (local.get $i) (local.get $oj)))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $l2)))
      (local.set $i (i32.const 0))
      (block $e3 (loop $l3
        (br_if $e3 (i32.ge_s (local.get $i) (local.get $n)))
        (call $set (i32.const 8832) (local.get $j) (local.get $i) (call $get (i32.const 8448) (local.get $i) (local.get $oj)))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $l3)))
      (local.set $j (i32.add (local.get $j) (i32.const 1)))
      (br $l)))
    ;; sign convention
    (local.set $j (i32.const 0))
    (block $e (loop $l
      (br_if $e (i32.ge_s (local.get $j) (local.get $n)))
      (local.set $first (f64.const 0))
      (local.set $i (i32.const 0))
      (block $e2 (loop $l2
        (br_if $e2 (i32.ge_s (local.get $i) (local.get $m)))
        (local.set $x (call $get (i32.const 8704) (local.get $i) (local.get $j)))
        (if (f64.gt (f64.abs (local.get $x)) (f64.const 1e-9))
          (then (local.set $first (local.get $x)) (br $e2)))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $l2)))
      (if (f64.lt (local.get $first) (f64.const 0))
        (then
          (local.set $i (i32.const 0))
          (block $e3 (loop $l3
            (br_if $e3 (i32.ge_s (local.get $i) (local.get $m)))
            (call $set (i32.const 8704) (local.get $i) (local.get $j) (f64.neg (call $get (i32.const 8704) (local.get $i) (local.get $j))))
            (local.set $i (i32.add (local.get $i) (i32.const 1)))
            (br $l3)))
          (local.set $i (i32.const 0))
          (block $e4 (loop $l4
            (br_if $e4 (i32.ge_s (local.get $i) (local.get $n)))
            (call $set (i32.const 8832) (local.get $j) (local.get $i) (f64.neg (call $get (i32.const 8832) (local.get $j) (local.get $i))))
            (local.set $i (i32.add (local.get $i) (i32.const 1)))
            (br $l4)))))
      (local.set $j (i32.add (local.get $j) (i32.const 1)))
      (br $l)))
  )

  (func (export "_start")
    (local $idx i32) (local $m i32) (local $n i32) (local $i i32) (local $j i32) (local $k i32)
    (local $sum f64) (local $err f64) (local $e f64)
    (local.set $n (i32.const 2))
    (block $idone (loop $iloop
      (br_if $idone (i32.ge_s (local.get $idx) (i32.const 2)))
      ;; load the matrix
      (if (i32.eqz (local.get $idx))
        (then
          (local.set $m (i32.const 2))
          (call $set (i32.const 8192) (i32.const 0) (i32.const 0) (f64.const 3))
          (call $set (i32.const 8192) (i32.const 0) (i32.const 1) (f64.const 0))
          (call $set (i32.const 8192) (i32.const 1) (i32.const 0) (f64.const 4))
          (call $set (i32.const 8192) (i32.const 1) (i32.const 1) (f64.const 5)))
        (else
          (local.set $m (i32.const 3))
          (call $set (i32.const 8192) (i32.const 0) (i32.const 0) (f64.const 1))
          (call $set (i32.const 8192) (i32.const 0) (i32.const 1) (f64.const 2))
          (call $set (i32.const 8192) (i32.const 1) (i32.const 0) (f64.const 4))
          (call $set (i32.const 8192) (i32.const 1) (i32.const 1) (f64.const 5))
          (call $set (i32.const 8192) (i32.const 2) (i32.const 0) (f64.const 5))
          (call $set (i32.const 8192) (i32.const 2) (i32.const 1) (f64.const 3))))
      (call $svd (local.get $m) (local.get $n))
      (if (i32.gt_s (local.get $idx) (i32.const 0)) (then (call $putc (i32.const 10))))
      (call $puts (i32.const 64) (i32.const 3))
      (call $putc (i32.add (i32.const 48) (local.get $m)))
      (call $puts (i32.const 67) (i32.const 3))
      (call $putc (i32.add (i32.const 48) (local.get $n)))
      (call $puts (i32.const 70) (i32.const 3))
      (local.set $i (i32.const 0))
      (block $e (loop $l
        (br_if $e (i32.ge_s (local.get $i) (local.get $m)))
        (call $put_row (i32.const 8192) (local.get $i) (local.get $n))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $l)))
      (call $puts (i32.const 73) (i32.const 11))
      (local.set $i (i32.const 0))
      (block $e (loop $l
        (br_if $e (i32.ge_s (local.get $i) (local.get $m)))
        (call $put_row (i32.const 8704) (local.get $i) (local.get $n))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $l)))
      (call $puts (i32.const 84) (i32.const 18))
      (call $put_row (i32.const 9000) (i32.const 0) (local.get $n))
      (call $puts (i32.const 102) (i32.const 12))
      (local.set $i (i32.const 0))
      (block $e (loop $l
        (br_if $e (i32.ge_s (local.get $i) (local.get $n)))
        (call $put_row (i32.const 8832) (local.get $i) (local.get $n))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $l)))
      ;; U * Sigma * VT against A
      (local.set $err (f64.const 0))
      (local.set $i (i32.const 0))
      (block $e (loop $l
        (br_if $e (i32.ge_s (local.get $i) (local.get $m)))
        (local.set $j (i32.const 0))
        (block $e2 (loop $l2
          (br_if $e2 (i32.ge_s (local.get $j) (local.get $n)))
          (local.set $sum (f64.const 0))
          (local.set $k (i32.const 0))
          (block $e3 (loop $l3
            (br_if $e3 (i32.ge_s (local.get $k) (local.get $n)))
            (local.set $sum (f64.add (local.get $sum)
              (f64.mul
                (f64.mul (call $get (i32.const 8704) (local.get $i) (local.get $k))
                  (f64.load (i32.add (i32.const 9000) (i32.shl (local.get $k) (i32.const 3)))))
                (call $get (i32.const 8832) (local.get $k) (local.get $j)))))
            (local.set $k (i32.add (local.get $k) (i32.const 1)))
            (br $l3)))
          (local.set $e (f64.abs (f64.sub (local.get $sum) (call $get (i32.const 8192) (local.get $i) (local.get $j)))))
          (local.set $err (f64.max (local.get $err) (local.get $e)))
          (local.set $j (i32.add (local.get $j) (i32.const 1)))
          (br $l2)))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $l)))
      (call $puts (i32.const 114) (i32.const 30))
      (if (f64.lt (local.get $err) (f64.const 1e-12))
        (then (call $puts (i32.const 144) (i32.const 4)))
        (else (call $puts (i32.const 148) (i32.const 3))))
      (local.set $idx (i32.add (local.get $idx) (i32.const 1)))
      (br $iloop)))
    (call $flush)))
