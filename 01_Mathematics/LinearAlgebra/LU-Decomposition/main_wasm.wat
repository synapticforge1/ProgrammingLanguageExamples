;; Rosetta Code: LU decomposition - https://rosettacode.org/wiki/LU_decomposition
;; Transliterated from main_py.py (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI for output. Matrices are row-major f64 with a row stride of 4 (the largest is 4x4), so
;; example 1 (3x3) uses the top-left corner. Memory: A 1024, P 1152, A2 1280, L 1408, U 1536 (128 bytes each);
;; output buffer from 4096. Every value is fixed to prec decimals by hand: round |x| * 10^prec, then print the integer and
;; decimal digits (WASM has no float formatting).
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  (global $out (mut i32) (i32.const 4096))
  (global $n (mut i32) (i32.const 3))
  (global $A i32 (i32.const 1024))
  (global $P i32 (i32.const 1152))
  (global $A2 i32 (i32.const 1280))
  (global $L i32 (i32.const 1408))
  (global $U i32 (i32.const 1536))

  (data (i32.const 2048) "EXAMPLE 1:-\0a")
  (data (i32.const 2064) "\0aEXAMPLE 2:-\0a")

  ;; ---- output helpers ----
  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  (func $put_str (param $p i32) (param $len i32) (local $i i32)
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $i) (local.get $len)))
        (call $putc (i32.load8_u (i32.add (local.get $p) (local.get $i))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next))))

  (func $flush
    (i32.store (i32.const 0) (i32.const 4096))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 4096)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 4096)))

  ;; number of decimal digits of v
  (func $ndig (param $v i32) (result i32) (local $c i32)
    (local.set $c (i32.const 1))
    (block $done
      (loop $next
        (br_if $done (i32.lt_u (local.get $v) (i32.const 10)))
        (local.set $v (i32.div_u (local.get $v) (i32.const 10)))
        (local.set $c (i32.add (local.get $c) (i32.const 1)))
        (br $next)))
    (local.get $c))

  ;; v in decimal (unsigned), exactly nd digits wide (nd = $ndig of v), most significant first
  (func $put_u (param $v i32) (local $nd i32) (local $d i32) (local $p i32)
    (local.set $nd (call $ndig (local.get $v)))
    (local.set $p (i32.add (i32.const 16) (local.get $nd)))
    (loop $digits
      (local.set $p (i32.sub (local.get $p) (i32.const 1)))
      (i32.store8 (local.get $p)
        (i32.add (i32.const 48) (i32.rem_u (local.get $v) (i32.const 10))))
      (local.set $v (i32.div_u (local.get $v) (i32.const 10)))
      (br_if $digits (i32.gt_u (local.get $p) (i32.const 16))))
    (call $put_str (i32.const 16) (local.get $nd)))

  ;; x fixed to prec decimals (0 or 5), right-aligned to width
  (func $fixed (param $x f64) (param $width i32) (param $prec i32)
    (local $scale i32) (local $r i32) (local $ip i32) (local $frac i32) (local $len i32) (local $neg i32) (local $pad i32)
    (local.set $scale (i32.const 1))
    (if (i32.ne (local.get $prec) (i32.const 0)) (then (local.set $scale (i32.const 100000))))
    (local.set $neg (f64.lt (local.get $x) (f64.const 0)))
    (local.set $r (i32.trunc_f64_u
      (f64.nearest (f64.mul (f64.abs (local.get $x)) (f64.convert_i32_u (local.get $scale))))))
    (local.set $ip (i32.div_u (local.get $r) (local.get $scale)))
    (local.set $frac (i32.rem_u (local.get $r) (local.get $scale)))
    (local.set $len (i32.add (local.get $neg) (call $ndig (local.get $ip))))
    (if (i32.ne (local.get $prec) (i32.const 0))
      (then (local.set $len (i32.add (local.get $len) (i32.add (i32.const 1) (local.get $prec))))))
    (local.set $pad (i32.sub (local.get $width) (local.get $len)))
    (block $done
      (loop $sp
        (br_if $done (i32.le_s (local.get $pad) (i32.const 0)))
        (call $putc (i32.const 32))
        (local.set $pad (i32.sub (local.get $pad) (i32.const 1)))
        (br $sp)))
    (if (local.get $neg) (then (call $putc (i32.const 45))))
    (call $put_u (local.get $ip))
    (if (i32.ne (local.get $prec) (i32.const 0))
      (then
        (call $putc (i32.const 46))
        (local.set $pad (i32.sub (local.get $prec) (call $ndig (local.get $frac))))
        (block $zd
          (loop $zs
            (br_if $zd (i32.le_s (local.get $pad) (i32.const 0)))
            (call $putc (i32.const 48))
            (local.set $pad (i32.sub (local.get $pad) (i32.const 1)))
            (br $zs)))
        (call $put_u (local.get $frac)))))

  ;; ---- matrix access (row stride 4) ----
  (func $addr (param $m i32) (param $i i32) (param $j i32) (result i32)
    (i32.add (local.get $m)
      (i32.shl (i32.add (i32.shl (local.get $i) (i32.const 2)) (local.get $j)) (i32.const 3))))

  (func $ld (param $m i32) (param $i i32) (param $j i32) (result f64)
    (f64.load (call $addr (local.get $m) (local.get $i) (local.get $j))))

  (func $st (param $m i32) (param $i i32) (param $j i32) (param $v f64)
    (f64.store (call $addr (local.get $m) (local.get $i) (local.get $j)) (local.get $v)))

  (func $zero (param $m i32) (local $k i32)
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $k) (i32.const 16)))
        (f64.store (i32.add (local.get $m) (i32.shl (local.get $k) (i32.const 3))) (f64.const 0))
        (local.set $k (i32.add (local.get $k) (i32.const 1)))
        (br $next))))

  ;; title letter, ":" and the rows as "[ a  b  c ]"
  (func $print_matrix (param $m i32) (param $letter i32) (param $width i32) (param $prec i32)
    (local $i i32) (local $j i32)
    (call $putc (i32.const 10))
    (call $putc (local.get $letter))
    (call $putc (i32.const 58))
    (call $putc (i32.const 10))
    (block $rows_done
      (loop $rows
        (br_if $rows_done (i32.ge_u (local.get $i) (global.get $n)))
        (call $putc (i32.const 91))
        (call $putc (i32.const 32))
        (local.set $j (i32.const 0))
        (block $cols_done
          (loop $cols
            (br_if $cols_done (i32.ge_u (local.get $j) (global.get $n)))
            (if (i32.gt_u (local.get $j) (i32.const 0))
              (then (call $putc (i32.const 32)) (call $putc (i32.const 32))))
            (call $fixed (call $ld (local.get $m) (local.get $i) (local.get $j)) (local.get $width) (local.get $prec))
            (local.set $j (i32.add (local.get $j) (i32.const 1)))
            (br $cols)))
        (call $putc (i32.const 32))
        (call $putc (i32.const 93))
        (call $putc (i32.const 10))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $rows))))

  ;; ---- the algorithm ----
  (func $matmul (param $dst i32) (param $a i32) (param $b i32)
    (local $i i32) (local $j i32) (local $k i32) (local $s f64)
    (call $zero (local.get $dst))
    (block $id (loop $li
      (br_if $id (i32.ge_u (local.get $i) (global.get $n)))
      (local.set $j (i32.const 0))
      (block $jd (loop $lj
        (br_if $jd (i32.ge_u (local.get $j) (global.get $n)))
        (local.set $k (i32.const 0))
        (local.set $s (f64.const 0))
        (block $kd (loop $lk
          (br_if $kd (i32.ge_u (local.get $k) (global.get $n)))
          (local.set $s (f64.add (local.get $s)
            (f64.mul (call $ld (local.get $a) (local.get $i) (local.get $k))
                     (call $ld (local.get $b) (local.get $k) (local.get $j)))))
          (local.set $k (i32.add (local.get $k) (i32.const 1)))
          (br $lk)))
        (call $st (local.get $dst) (local.get $i) (local.get $j) (local.get $s))
        (local.set $j (i32.add (local.get $j) (i32.const 1)))
        (br $lj)))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br $li))))

  ;; the pivoting matrix of A in P
  (func $pivotize (local $i i32) (local $j i32) (local $row i32) (local $maxv f64) (local $c i32) (local $t f64)
    (call $zero (global.get $P))
    (block $d0 (loop $l0
      (br_if $d0 (i32.ge_u (local.get $i) (global.get $n)))
      (call $st (global.get $P) (local.get $i) (local.get $i) (f64.const 1))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br $l0)))
    (local.set $i (i32.const 0))
    (block $d1 (loop $l1
      (br_if $d1 (i32.ge_u (local.get $i) (global.get $n)))
      (local.set $maxv (call $ld (global.get $A) (local.get $i) (local.get $i)))
      (local.set $row (local.get $i))
      (local.set $j (local.get $i))
      (block $d2 (loop $l2
        (br_if $d2 (i32.ge_u (local.get $j) (global.get $n)))
        (if (f64.gt (call $ld (global.get $A) (local.get $j) (local.get $i)) (local.get $maxv))
          (then
            (local.set $maxv (call $ld (global.get $A) (local.get $j) (local.get $i)))
            (local.set $row (local.get $j))))
        (local.set $j (i32.add (local.get $j) (i32.const 1)))
        (br $l2)))
      (if (i32.ne (local.get $i) (local.get $row))
        (then
          (local.set $c (i32.const 0))
          (block $d3 (loop $l3
            (br_if $d3 (i32.ge_u (local.get $c) (global.get $n)))
            (local.set $t (call $ld (global.get $P) (local.get $i) (local.get $c)))
            (call $st (global.get $P) (local.get $i) (local.get $c) (call $ld (global.get $P) (local.get $row) (local.get $c)))
            (call $st (global.get $P) (local.get $row) (local.get $c) (local.get $t))
            (local.set $c (i32.add (local.get $c) (i32.const 1)))
            (br $l3)))))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br $l1))))

  ;; L and U with P A = L U
  (func $lu (local $i i32) (local $j i32) (local $k i32) (local $s f64)
    (call $zero (global.get $L))
    (call $zero (global.get $U))
    (call $pivotize)
    (call $matmul (global.get $A2) (global.get $P) (global.get $A))
    (block $jd (loop $lj
      (br_if $jd (i32.ge_u (local.get $j) (global.get $n)))
      (call $st (global.get $L) (local.get $j) (local.get $j) (f64.const 1))
      ;; U[i][j] for i = 0 .. j
      (local.set $i (i32.const 0))
      (block $id (loop $li
        (br_if $id (i32.gt_u (local.get $i) (local.get $j)))
        (local.set $s (f64.const 0))
        (local.set $k (i32.const 0))
        (block $kd (loop $lk
          (br_if $kd (i32.ge_u (local.get $k) (local.get $i)))
          (local.set $s (f64.add (local.get $s)
            (f64.mul (call $ld (global.get $U) (local.get $k) (local.get $j))
                     (call $ld (global.get $L) (local.get $i) (local.get $k)))))
          (local.set $k (i32.add (local.get $k) (i32.const 1)))
          (br $lk)))
        (call $st (global.get $U) (local.get $i) (local.get $j)
          (f64.sub (call $ld (global.get $A2) (local.get $i) (local.get $j)) (local.get $s)))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $li)))
      ;; L[i][j] for i = j .. n-1
      (local.set $i (local.get $j))
      (block $id2 (loop $li2
        (br_if $id2 (i32.ge_u (local.get $i) (global.get $n)))
        (local.set $s (f64.const 0))
        (local.set $k (i32.const 0))
        (block $kd2 (loop $lk2
          (br_if $kd2 (i32.ge_u (local.get $k) (local.get $j)))
          (local.set $s (f64.add (local.get $s)
            (f64.mul (call $ld (global.get $U) (local.get $k) (local.get $j))
                     (call $ld (global.get $L) (local.get $i) (local.get $k)))))
          (local.set $k (i32.add (local.get $k) (i32.const 1)))
          (br $lk2)))
        (call $st (global.get $L) (local.get $i) (local.get $j)
          (f64.div (f64.sub (call $ld (global.get $A2) (local.get $i) (local.get $j)) (local.get $s))
                   (call $ld (global.get $U) (local.get $j) (local.get $j))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $li2)))
      (local.set $j (i32.add (local.get $j) (i32.const 1)))
      (br $lj))))

  ;; ---- the test matrices (row-major, stored into A) ----
  (func $load1
    (call $st (global.get $A) (i32.const 0) (i32.const 0) (f64.const 1))
    (call $st (global.get $A) (i32.const 0) (i32.const 1) (f64.const 3))
    (call $st (global.get $A) (i32.const 0) (i32.const 2) (f64.const 5))
    (call $st (global.get $A) (i32.const 1) (i32.const 0) (f64.const 2))
    (call $st (global.get $A) (i32.const 1) (i32.const 1) (f64.const 4))
    (call $st (global.get $A) (i32.const 1) (i32.const 2) (f64.const 7))
    (call $st (global.get $A) (i32.const 2) (i32.const 0) (f64.const 1))
    (call $st (global.get $A) (i32.const 2) (i32.const 1) (f64.const 1))
    (call $st (global.get $A) (i32.const 2) (i32.const 2) (f64.const 0)))

  (func $load2
    (call $st (global.get $A) (i32.const 0) (i32.const 0) (f64.const 11))
    (call $st (global.get $A) (i32.const 0) (i32.const 1) (f64.const 9))
    (call $st (global.get $A) (i32.const 0) (i32.const 2) (f64.const 24))
    (call $st (global.get $A) (i32.const 0) (i32.const 3) (f64.const 2))
    (call $st (global.get $A) (i32.const 1) (i32.const 0) (f64.const 1))
    (call $st (global.get $A) (i32.const 1) (i32.const 1) (f64.const 5))
    (call $st (global.get $A) (i32.const 1) (i32.const 2) (f64.const 2))
    (call $st (global.get $A) (i32.const 1) (i32.const 3) (f64.const 6))
    (call $st (global.get $A) (i32.const 2) (i32.const 0) (f64.const 3))
    (call $st (global.get $A) (i32.const 2) (i32.const 1) (f64.const 17))
    (call $st (global.get $A) (i32.const 2) (i32.const 2) (f64.const 18))
    (call $st (global.get $A) (i32.const 2) (i32.const 3) (f64.const 1))
    (call $st (global.get $A) (i32.const 3) (i32.const 0) (f64.const 2))
    (call $st (global.get $A) (i32.const 3) (i32.const 1) (f64.const 5))
    (call $st (global.get $A) (i32.const 3) (i32.const 2) (f64.const 7))
    (call $st (global.get $A) (i32.const 3) (i32.const 3) (f64.const 1)))

  (func $show (param $wa i32)
    (call $lu)
    (call $print_matrix (global.get $A) (i32.const 65) (local.get $wa) (i32.const 0))
    (call $print_matrix (global.get $L) (i32.const 76) (i32.const 7) (i32.const 5))
    (call $print_matrix (global.get $U) (i32.const 85) (i32.const 8) (i32.const 5))
    (call $print_matrix (global.get $P) (i32.const 80) (i32.const 1) (i32.const 0)))

  (func (export "_start")
    (global.set $n (i32.const 3))
    (call $load1)
    (call $put_str (i32.const 2048) (i32.const 12))
    (call $show (i32.const 1))
    (global.set $n (i32.const 4))
    (call $load2)
    (call $put_str (i32.const 2064) (i32.const 13))
    (call $show (i32.const 2))
    (call $flush)))
