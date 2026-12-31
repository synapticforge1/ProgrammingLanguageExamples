;; Rosetta Code: Conjugate transpose - https://rosettacode.org/wiki/Conjugate_transpose
;; Transliterated from main_py.py (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; Output "%g%+gj" as main_py.py prints it: $fmtg writes C's "%g" (6 significant digits) by hand for the values here, and a negative
;; zero is found from the sign bit. Every matrix is square (n x n), stored as pairs of f64 (re, im) in linear memory.
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7      iovec for fd_write      8..11  bytes-written result
  ;;   0x100..   text constants          0x400..0x13ff  output buffer
  ;;   0x2000 A   0x2200 CT (conjugate transpose)   0x2400 P1 (A*CT)   0x2600 P2 (CT*A)   0x2800 ID (identity)
  ;;   0x3000    9 field strings of 32 bytes, their lengths at 0x3200 (i32 each)   0x3400  digit scratch
  (data (i32.const 0x100) "Matrix:\n")
  (data (i32.const 0x110) "Its conjugate transpose:\n")
  (data (i32.const 0x130) "Hermitian? ")
  (data (i32.const 0x140) "Normal?    ")
  (data (i32.const 0x150) "Unitary?   ")
  (data (i32.const 0x160) "True")
  (data (i32.const 0x168) "False")
  (data (i32.const 0x170) ".\n")
  (data (i32.const 0x174) ", ")

  (global $olen (mut i32) (i32.const 0))
  (global $n (mut i32) (i32.const 0))

  (func $putc (param $c i32)
    (i32.store8 (i32.add (i32.const 0x400) (global.get $olen)) (local.get $c))
    (global.set $olen (i32.add (global.get $olen) (i32.const 1))))

  (func $put_str (param $p i32) (param $len i32)
    (local $i i32)
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $i) (local.get $len)))
        (call $putc (i32.load8_u (i32.add (local.get $p) (local.get $i))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next))))

  (func $flush
    (i32.store (i32.const 0) (i32.const 0x400))
    (i32.store (i32.const 4) (global.get $olen))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8))))

  ;; address of element (i, j) of the matrix at base
  (func $at (param $base i32) (param $i i32) (param $j i32) (result i32)
    (i32.add (local.get $base)
      (i32.shl (i32.add (i32.mul (local.get $i) (global.get $n)) (local.get $j)) (i32.const 4))))

  (func $setc (param $i i32) (param $j i32) (param $re f64) (param $im f64)
    (local $p i32)
    (local.set $p (call $at (i32.const 0x2000) (local.get $i) (local.get $j)))
    (f64.store (local.get $p) (local.get $re))
    (f64.store offset=8 (local.get $p) (local.get $im)))

  ;; the three test matrices of main_py.py
  (func $fill (param $k i32)
    (local $x f64) (local $i i32)
    ;; clear A
    (block $cd
      (loop $cl
        (br_if $cd (i32.ge_u (local.get $i) (i32.const 36)))
        (i32.store (i32.add (i32.const 0x2000) (i32.shl (local.get $i) (i32.const 2))) (i32.const 0))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $cl)))
    (if (i32.eq (local.get $k) (i32.const 0))
      (then
        (global.set $n (i32.const 2))
        (call $setc (i32.const 0) (i32.const 0) (f64.const 3) (f64.const 0))
        (call $setc (i32.const 0) (i32.const 1) (f64.const 2) (f64.const 1))
        (call $setc (i32.const 1) (i32.const 0) (f64.const 2) (f64.const -1))
        (call $setc (i32.const 1) (i32.const 1) (f64.const 1) (f64.const 0))))
    (if (i32.eq (local.get $k) (i32.const 1))
      (then
        (global.set $n (i32.const 3))
        (call $setc (i32.const 0) (i32.const 0) (f64.const 1) (f64.const 0))
        (call $setc (i32.const 0) (i32.const 1) (f64.const 1) (f64.const 0))
        (call $setc (i32.const 0) (i32.const 2) (f64.const 0) (f64.const 0))
        (call $setc (i32.const 1) (i32.const 0) (f64.const 0) (f64.const 0))
        (call $setc (i32.const 1) (i32.const 1) (f64.const 1) (f64.const 0))
        (call $setc (i32.const 1) (i32.const 2) (f64.const 1) (f64.const 0))
        (call $setc (i32.const 2) (i32.const 0) (f64.const 1) (f64.const 0))
        (call $setc (i32.const 2) (i32.const 1) (f64.const 0) (f64.const 0))
        (call $setc (i32.const 2) (i32.const 2) (f64.const 1) (f64.const 0))))
    (if (i32.eq (local.get $k) (i32.const 2))
      (then
        (global.set $n (i32.const 3))
        (local.set $x (f64.div (f64.sqrt (f64.const 2)) (f64.const 2)))
        (call $setc (i32.const 0) (i32.const 0) (local.get $x) (f64.const 0))
        (call $setc (i32.const 0) (i32.const 1) (local.get $x) (f64.const 0))
        (call $setc (i32.const 1) (i32.const 0) (f64.const 0) (f64.neg (local.get $x)))
        (call $setc (i32.const 1) (i32.const 1) (f64.const 0) (local.get $x))
        (call $setc (i32.const 2) (i32.const 2) (f64.const 0) (f64.const 1)))))

  ;; CT[i][j] = conj(A[j][i])
  (func $conj_transpose
    (local $i i32) (local $j i32) (local $s i32) (local $d i32)
    (block $bi
      (loop $li
        (br_if $bi (i32.ge_u (local.get $i) (global.get $n)))
        (local.set $j (i32.const 0))
        (block $bj
          (loop $lj
            (br_if $bj (i32.ge_u (local.get $j) (global.get $n)))
            (local.set $s (call $at (i32.const 0x2000) (local.get $j) (local.get $i)))
            (local.set $d (call $at (i32.const 0x2200) (local.get $i) (local.get $j)))
            (f64.store (local.get $d) (f64.load (local.get $s)))
            (f64.store offset=8 (local.get $d) (f64.neg (f64.load offset=8 (local.get $s))))
            (local.set $j (i32.add (local.get $j) (i32.const 1)))
            (br $lj)))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $li))))

  ;; out = a * b
  (func $mmul (param $a i32) (param $b i32) (param $out i32)
    (local $i i32) (local $j i32) (local $k i32)
    (local $sr f64) (local $si f64) (local $pa i32) (local $pb i32)
    (local $ar f64) (local $ai f64) (local $br f64) (local $bi f64) (local $po i32)
    (block $bi_
      (loop $li
        (br_if $bi_ (i32.ge_u (local.get $i) (global.get $n)))
        (local.set $j (i32.const 0))
        (block $bj
          (loop $lj
            (br_if $bj (i32.ge_u (local.get $j) (global.get $n)))
            (local.set $sr (f64.const 0))
            (local.set $si (f64.const 0))
            (local.set $k (i32.const 0))
            (block $bk
              (loop $lk
                (br_if $bk (i32.ge_u (local.get $k) (global.get $n)))
                (local.set $pa (call $at (local.get $a) (local.get $i) (local.get $k)))
                (local.set $pb (call $at (local.get $b) (local.get $k) (local.get $j)))
                (local.set $ar (f64.load (local.get $pa)))
                (local.set $ai (f64.load offset=8 (local.get $pa)))
                (local.set $br (f64.load (local.get $pb)))
                (local.set $bi (f64.load offset=8 (local.get $pb)))
                (local.set $sr (f64.add (local.get $sr)
                  (f64.sub (f64.mul (local.get $ar) (local.get $br)) (f64.mul (local.get $ai) (local.get $bi)))))
                (local.set $si (f64.add (local.get $si)
                  (f64.add (f64.mul (local.get $ar) (local.get $bi)) (f64.mul (local.get $ai) (local.get $br)))))
                (local.set $k (i32.add (local.get $k) (i32.const 1)))
                (br $lk)))
            (local.set $po (call $at (local.get $out) (local.get $i) (local.get $j)))
            (f64.store (local.get $po) (local.get $sr))
            (f64.store offset=8 (local.get $po) (local.get $si))
            (local.set $j (i32.add (local.get $j) (i32.const 1)))
            (br $lj)))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $li))))

  ;; ID = identity (n x n)
  (func $mi
    (local $i i32) (local $j i32) (local $p i32)
    (block $bi
      (loop $li
        (br_if $bi (i32.ge_u (local.get $i) (global.get $n)))
        (local.set $j (i32.const 0))
        (block $bj
          (loop $lj
            (br_if $bj (i32.ge_u (local.get $j) (global.get $n)))
            (local.set $p (call $at (i32.const 0x2800) (local.get $i) (local.get $j)))
            (f64.store offset=8 (local.get $p) (f64.const 0))
            (if (i32.eq (local.get $i) (local.get $j))
              (then (f64.store (local.get $p) (f64.const 1)))
              (else (f64.store (local.get $p) (f64.const 0))))
            (local.set $j (i32.add (local.get $j) (i32.const 1)))
            (br $lj)))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $li))))

  ;; 1 when every part of a and b differs by less than 1e-14
  (func $eq (param $a i32) (param $b i32) (result i32)
    (local $i i32) (local $j i32) (local $pa i32) (local $pb i32)
    (block $bi
      (loop $li
        (br_if $bi (i32.ge_u (local.get $i) (global.get $n)))
        (local.set $j (i32.const 0))
        (block $bj
          (loop $lj
            (br_if $bj (i32.ge_u (local.get $j) (global.get $n)))
            (local.set $pa (call $at (local.get $a) (local.get $i) (local.get $j)))
            (local.set $pb (call $at (local.get $b) (local.get $i) (local.get $j)))
            (if (i32.eqz (i32.and
                  (f64.lt (f64.abs (f64.sub (f64.load (local.get $pa)) (f64.load (local.get $pb)))) (f64.const 1e-14))
                  (f64.lt (f64.abs (f64.sub (f64.load offset=8 (local.get $pa)) (f64.load offset=8 (local.get $pb)))) (f64.const 1e-14))))
              (then (return (i32.const 0))))
            (local.set $j (i32.add (local.get $j) (i32.const 1)))
            (br $lj)))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $li)))
    (i32.const 1))

  ;; C printf "%g" (6 significant digits) of x written at dst; plus = always show a sign; returns the length
  (func $fmtg (param $x f64) (param $plus i32) (param $dst i32) (result i32)
    (local $pos i32) (local $a f64) (local $t f64) (local $e i32) (local $dec i32) (local $p f64)
    (local $n i64) (local $dl i32) (local $ip i32) (local $fend i32) (local $q i32) (local $i i32)
    (if (i64.lt_s (i64.reinterpret_f64 (local.get $x)) (i64.const 0))
      (then
        (i32.store8 (local.get $dst) (i32.const 45))
        (local.set $pos (i32.const 1)))
      (else
        (if (local.get $plus)
          (then
            (i32.store8 (local.get $dst) (i32.const 43))
            (local.set $pos (i32.const 1))))))
    (local.set $a (f64.abs (local.get $x)))
    (if (f64.eq (local.get $a) (f64.const 0))
      (then
        (i32.store8 (i32.add (local.get $dst) (local.get $pos)) (i32.const 48))
        (return (i32.add (local.get $pos) (i32.const 1)))))
    ;; exponent e of the leading digit
    (local.set $t (local.get $a))
    (block $d1
      (loop $l1
        (br_if $d1 (f64.lt (local.get $t) (f64.const 10)))
        (local.set $t (f64.div (local.get $t) (f64.const 10)))
        (local.set $e (i32.add (local.get $e) (i32.const 1)))
        (br $l1)))
    (block $d2
      (loop $l2
        (br_if $d2 (f64.ge (local.get $t) (f64.const 1)))
        (local.set $t (f64.mul (local.get $t) (f64.const 10)))
        (local.set $e (i32.sub (local.get $e) (i32.const 1)))
        (br $l2)))
    (local.set $dec (i32.sub (i32.const 5) (local.get $e)))
    (if (i32.lt_s (local.get $dec) (i32.const 0)) (then (local.set $dec (i32.const 0))))
    (local.set $p (f64.const 1))
    (block $d3
      (loop $l3
        (br_if $d3 (i32.ge_s (local.get $i) (local.get $dec)))
        (local.set $p (f64.mul (local.get $p) (f64.const 10)))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $l3)))
    (local.set $n (i64.trunc_f64_u (f64.nearest (f64.mul (local.get $a) (local.get $p)))))
    ;; digits, least significant first, at 0x3400
    (block $d4
      (loop $l4
        (i32.store8 (i32.add (i32.const 0x3400) (local.get $dl))
          (i32.add (i32.const 48) (i32.wrap_i64 (i64.rem_u (local.get $n) (i64.const 10)))))
        (local.set $n (i64.div_u (local.get $n) (i64.const 10)))
        (local.set $dl (i32.add (local.get $dl) (i32.const 1)))
        (br_if $l4 (i64.ne (local.get $n) (i64.const 0)))))
    (block $d5
      (loop $l5
        (br_if $d5 (i32.ge_s (local.get $dl) (i32.add (local.get $dec) (i32.const 1))))
        (i32.store8 (i32.add (i32.const 0x3400) (local.get $dl)) (i32.const 48))
        (local.set $dl (i32.add (local.get $dl) (i32.const 1)))
        (br $l5)))
    (local.set $ip (i32.sub (local.get $dl) (local.get $dec)))
    ;; whole part
    (local.set $q (i32.const 0))
    (block $d6
      (loop $l6
        (br_if $d6 (i32.ge_s (local.get $q) (local.get $ip)))
        (i32.store8 (i32.add (local.get $dst) (local.get $pos))
          (i32.load8_u (i32.add (i32.const 0x3400) (i32.sub (i32.sub (local.get $dl) (i32.const 1)) (local.get $q)))))
        (local.set $pos (i32.add (local.get $pos) (i32.const 1)))
        (local.set $q (i32.add (local.get $q) (i32.const 1)))
        (br $l6)))
    ;; fraction without trailing zeros
    (if (i32.gt_s (local.get $dec) (i32.const 0))
      (then
        (local.set $fend (local.get $dl))
        (block $d7
          (loop $l7
            (br_if $d7 (i32.le_s (local.get $fend) (local.get $ip)))
            (br_if $d7 (i32.ne
              (i32.load8_u (i32.add (i32.const 0x3400) (i32.sub (local.get $dl) (local.get $fend))))
              (i32.const 48)))
            (local.set $fend (i32.sub (local.get $fend) (i32.const 1)))
            (br $l7)))
        (if (i32.gt_s (local.get $fend) (local.get $ip))
          (then
            (i32.store8 (i32.add (local.get $dst) (local.get $pos)) (i32.const 46))
            (local.set $pos (i32.add (local.get $pos) (i32.const 1)))
            (local.set $q (local.get $ip))
            (block $d8
              (loop $l8
                (br_if $d8 (i32.ge_s (local.get $q) (local.get $fend)))
                (i32.store8 (i32.add (local.get $dst) (local.get $pos))
                  (i32.load8_u (i32.add (i32.const 0x3400) (i32.sub (i32.sub (local.get $dl) (i32.const 1)) (local.get $q)))))
                (local.set $pos (i32.add (local.get $pos) (i32.const 1)))
                (local.set $q (i32.add (local.get $q) (i32.const 1)))
                (br $l8)))))))
    (local.get $pos))

  (func $printm (param $base i32)
    (local $i i32) (local $j i32) (local $idx i32) (local $dst i32) (local $l i32) (local $w i32) (local $p i32) (local $s i32)
    (block $bi
      (loop $li
        (br_if $bi (i32.ge_u (local.get $i) (global.get $n)))
        (local.set $j (i32.const 0))
        (block $bj
          (loop $lj
            (br_if $bj (i32.ge_u (local.get $j) (global.get $n)))
            (local.set $idx (i32.add (i32.mul (local.get $i) (global.get $n)) (local.get $j)))
            (local.set $dst (i32.add (i32.const 0x3000) (i32.shl (local.get $idx) (i32.const 5))))
            (local.set $p (call $at (local.get $base) (local.get $i) (local.get $j)))
            (local.set $l (call $fmtg (f64.load (local.get $p)) (i32.const 0) (local.get $dst)))
            (local.set $l (i32.add (local.get $l)
              (call $fmtg (f64.load offset=8 (local.get $p)) (i32.const 1) (i32.add (local.get $dst) (local.get $l)))))
            (i32.store8 (i32.add (local.get $dst) (local.get $l)) (i32.const 106))
            (local.set $l (i32.add (local.get $l) (i32.const 1)))
            (i32.store (i32.add (i32.const 0x3200) (i32.shl (local.get $idx) (i32.const 2))) (local.get $l))
            (if (i32.gt_u (local.get $l) (local.get $w)) (then (local.set $w (local.get $l))))
            (local.set $j (i32.add (local.get $j) (i32.const 1)))
            (br $lj)))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $li)))
    (local.set $i (i32.const 0))
    (block $ci
      (loop $mi_
        (br_if $ci (i32.ge_u (local.get $i) (global.get $n)))
        (local.set $j (i32.const 0))
        (block $cj
          (loop $mj
            (br_if $cj (i32.ge_u (local.get $j) (global.get $n)))
            (local.set $idx (i32.add (i32.mul (local.get $i) (global.get $n)) (local.get $j)))
            (if (i32.gt_u (local.get $j) (i32.const 0)) (then (call $put_str (i32.const 0x174) (i32.const 2))))
            (local.set $l (i32.load (i32.add (i32.const 0x3200) (i32.shl (local.get $idx) (i32.const 2)))))
            (local.set $s (local.get $l))
            (block $dp
              (loop $lp
                (br_if $dp (i32.ge_u (local.get $s) (local.get $w)))
                (call $putc (i32.const 32))
                (local.set $s (i32.add (local.get $s) (i32.const 1)))
                (br $lp)))
            (call $put_str (i32.add (i32.const 0x3000) (i32.shl (local.get $idx) (i32.const 5))) (local.get $l))
            (local.set $j (i32.add (local.get $j) (i32.const 1)))
            (br $mj)))
        (call $putc (i32.const 10))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $mi_))))

  (func $putbool (param $b i32)
    (if (local.get $b)
      (then (call $put_str (i32.const 0x160) (i32.const 4)))
      (else (call $put_str (i32.const 0x168) (i32.const 5))))
    (call $put_str (i32.const 0x170) (i32.const 2)))

  (func (export "_start")
    (local $k i32) (local $h i32) (local $nm i32) (local $u i32)
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $k) (i32.const 3)))
        (call $fill (local.get $k))
        (call $conj_transpose)
        (call $mmul (i32.const 0x2000) (i32.const 0x2200) (i32.const 0x2400))
        (call $mmul (i32.const 0x2200) (i32.const 0x2000) (i32.const 0x2600))
        (call $mi)
        (local.set $h (call $eq (i32.const 0x2000) (i32.const 0x2200)))
        (local.set $nm (call $eq (i32.const 0x2400) (i32.const 0x2600)))
        (local.set $u (i32.and (local.get $nm) (call $eq (i32.const 0x2400) (i32.const 0x2800))))
        (call $putc (i32.const 10))
        (call $put_str (i32.const 0x100) (i32.const 8))
        (call $printm (i32.const 0x2000))
        (call $put_str (i32.const 0x110) (i32.const 25))
        (call $printm (i32.const 0x2200))
        (call $put_str (i32.const 0x130) (i32.const 11))
        (call $putbool (local.get $h))
        (call $put_str (i32.const 0x140) (i32.const 11))
        (call $putbool (local.get $nm))
        (call $put_str (i32.const 0x150) (i32.const 11))
        (call $putbool (local.get $u))
        (local.set $k (i32.add (local.get $k) (i32.const 1)))
        (br $next)))
    (call $flush)))
