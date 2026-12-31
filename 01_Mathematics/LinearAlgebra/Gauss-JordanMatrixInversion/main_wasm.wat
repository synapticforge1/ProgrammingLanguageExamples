;; Rosetta Code: Gauss-Jordan matrix inversion - https://rosettacode.org/wiki/Gauss-Jordan_matrix_inversion
;; Transliterated from main_py.py (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly has no float formatter: $fmt10 writes a value as %10.6f by hand (scale by 1e6, round half up, pad to width 10).
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7     iovec for fd_write        8..11   bytes-written result
  ;;   64..     titles                    1024..  augmented matrix [A | I], 3 rows x 6 f64
  ;;   1280..   matrix A (9 f64)          1360..  matrix B (9 f64)
  ;;   1536..   inverse (9 f64)           4096..  output buffer (flushed once at the end)
  (data (i32.const 64) "Inverse of A is :")   ;; 64, 17 bytes
  (data (i32.const 96) "Inverse of B is :")   ;; 96, 17 bytes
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

  ;; unsigned decimal
  (func $put_u (param $v i32)
    (if (i32.ge_u (local.get $v) (i32.const 10))
      (then (call $put_u (i32.div_u (local.get $v) (i32.const 10)))))
    (call $putc (i32.add (i32.const 48) (i32.rem_u (local.get $v) (i32.const 10)))))

  (func $ndig (param $v i32) (result i32)
    (local $n i32)
    (local.set $n (i32.const 1))
    (block $done
      (loop $l
        (br_if $done (i32.lt_u (local.get $v) (i32.const 10)))
        (local.set $v (i32.div_u (local.get $v) (i32.const 10)))
        (local.set $n (i32.add (local.get $n) (i32.const 1)))
        (br $l)))
    (local.get $n))

  ;; one value as %10.6f
  (func $fmt10 (param $x f64)
    (local $neg i32) (local $v i64) (local $ip i32) (local $fp i32) (local $len i32) (local $div i32) (local $k i32)
    (local.set $neg (f64.lt (local.get $x) (f64.const 0)))
    (local.set $v (i64.trunc_f64_s
      (f64.floor (f64.add (f64.mul (f64.abs (local.get $x)) (f64.const 1000000)) (f64.const 0.5)))))
    (local.set $ip (i32.wrap_i64 (i64.div_u (local.get $v) (i64.const 1000000))))
    (local.set $fp (i32.wrap_i64 (i64.rem_u (local.get $v) (i64.const 1000000))))
    (local.set $len (i32.add (i32.add (local.get $neg) (call $ndig (local.get $ip))) (i32.const 7)))
    (block $padded
      (loop $pad
        (br_if $padded (i32.ge_s (local.get $len) (i32.const 10)))
        (call $putc (i32.const 32))
        (local.set $len (i32.add (local.get $len) (i32.const 1)))
        (br $pad)))
    (if (local.get $neg) (then (call $putc (i32.const 45))))
    (call $put_u (local.get $ip))
    (call $putc (i32.const 46))
    (local.set $div (i32.const 100000))
    (loop $dl
      (call $putc (i32.add (i32.const 48)
        (i32.rem_u (i32.div_u (local.get $fp) (local.get $div)) (i32.const 10))))
      (local.set $div (i32.div_u (local.get $div) (i32.const 10)))
      (local.set $k (i32.add (local.get $k) (i32.const 1)))
      (br_if $dl (i32.lt_s (local.get $k) (i32.const 6)))))

  ;; ---- the augmented matrix [A | I]: 3 rows x 6 columns at 1024 ----
  (func $get (param $r i32) (param $c i32) (result f64)
    (f64.load (i32.add (i32.const 1024)
      (i32.shl (i32.add (i32.mul (local.get $r) (i32.const 6)) (local.get $c)) (i32.const 3)))))

  (func $set (param $r i32) (param $c i32) (param $v f64)
    (f64.store (i32.add (i32.const 1024)
      (i32.shl (i32.add (i32.mul (local.get $r) (i32.const 6)) (local.get $c)) (i32.const 3)))
      (local.get $v)))

  ;; reduced row echelon form, in place (row_count 3, col_count 6)
  (func $rref
    (local $lead i32) (local $r i32) (local $i i32) (local $j i32) (local $k i32)
    (local $div f64) (local $mult f64) (local $t f64)
    (block $done
      (loop $rl
        (br_if $done (i32.ge_s (local.get $r) (i32.const 3)))
        (br_if $done (i32.le_s (i32.const 6) (local.get $lead)))
        (local.set $i (local.get $r))
        (block $found
          (loop $wl
            (br_if $found (f64.ne (call $get (local.get $i) (local.get $lead)) (f64.const 0)))
            (local.set $i (i32.add (local.get $i) (i32.const 1)))
            (if (i32.eq (local.get $i) (i32.const 3))
              (then
                (local.set $i (local.get $r))
                (local.set $lead (i32.add (local.get $lead) (i32.const 1)))
                (br_if $done (i32.eq (local.get $lead) (i32.const 6)))))
            (br $wl)))
        ;; swap rows i and r
        (local.set $j (i32.const 0))
        (loop $sw
          (local.set $t (call $get (local.get $i) (local.get $j)))
          (call $set (local.get $i) (local.get $j) (call $get (local.get $r) (local.get $j)))
          (call $set (local.get $r) (local.get $j) (local.get $t))
          (local.set $j (i32.add (local.get $j) (i32.const 1)))
          (br_if $sw (i32.lt_s (local.get $j) (i32.const 6))))
        ;; scale row r so the pivot is 1
        (local.set $div (call $get (local.get $r) (local.get $lead)))
        (if (f64.ne (local.get $div) (f64.const 0))
          (then
            (local.set $j (i32.const 0))
            (loop $sc
              (call $set (local.get $r) (local.get $j)
                (f64.div (call $get (local.get $r) (local.get $j)) (local.get $div)))
              (local.set $j (i32.add (local.get $j) (i32.const 1)))
              (br_if $sc (i32.lt_s (local.get $j) (i32.const 6))))))
        ;; clear the pivot column in the other rows
        (local.set $k (i32.const 0))
        (loop $kl
          (if (i32.ne (local.get $k) (local.get $r))
            (then
              (local.set $mult (call $get (local.get $k) (local.get $lead)))
              (local.set $j (i32.const 0))
              (loop $el
                (call $set (local.get $k) (local.get $j)
                  (f64.sub (call $get (local.get $k) (local.get $j))
                    (f64.mul (call $get (local.get $r) (local.get $j)) (local.get $mult))))
                (local.set $j (i32.add (local.get $j) (i32.const 1)))
                (br_if $el (i32.lt_s (local.get $j) (i32.const 6))))))
          (local.set $k (i32.add (local.get $k) (i32.const 1)))
          (br_if $kl (i32.lt_s (local.get $k) (i32.const 3))))
        (local.set $lead (i32.add (local.get $lead) (i32.const 1)))
        (local.set $r (i32.add (local.get $r) (i32.const 1)))
        (br $rl))))

  ;; inverse of the 3x3 matrix at $src into 1536
  (func $inverse (param $src i32)
    (local $i i32) (local $j i32)
    (loop $il
      (local.set $j (i32.const 0))
      (loop $jl
        (call $set (local.get $i) (local.get $j)
          (f64.load (i32.add (local.get $src)
            (i32.shl (i32.add (i32.mul (local.get $i) (i32.const 3)) (local.get $j)) (i32.const 3)))))
        ;; augment by identity matrix to the right
        (call $set (local.get $i) (i32.add (local.get $j) (i32.const 3))
          (select (f64.const 1) (f64.const 0) (i32.eq (local.get $i) (local.get $j))))
        (local.set $j (i32.add (local.get $j) (i32.const 1)))
        (br_if $jl (i32.lt_s (local.get $j) (i32.const 3))))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $il (i32.lt_s (local.get $i) (i32.const 3))))
    (call $rref)
    (local.set $i (i32.const 0))
    (loop $il2
      (local.set $j (i32.const 0))
      (loop $jl2
        (f64.store (i32.add (i32.const 1536)
          (i32.shl (i32.add (i32.mul (local.get $i) (i32.const 3)) (local.get $j)) (i32.const 3)))
          (call $get (local.get $i) (i32.add (local.get $j) (i32.const 3))))
        (local.set $j (i32.add (local.get $j) (i32.const 1)))
        (br_if $jl2 (i32.lt_s (local.get $j) (i32.const 3))))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $il2 (i32.lt_s (local.get $i) (i32.const 3)))))

  ;; print the inverse at 1536 under the title at $title
  (func $show (param $title i32)
    (local $r i32) (local $c i32)
    (call $puts (local.get $title) (i32.const 17))
    (call $putc (i32.const 10))
    (call $putc (i32.const 10))
    (loop $rl
      (if (i32.eqz (local.get $r))
        (then (call $putc (i32.const 91)) (call $putc (i32.const 91)))
        (else (call $putc (i32.const 32)) (call $putc (i32.const 91))))
      (local.set $c (i32.const 0))
      (loop $cl
        (if (i32.gt_s (local.get $c) (i32.const 0)) (then (call $putc (i32.const 32))))
        (call $fmt10 (f64.load (i32.add (i32.const 1536)
          (i32.shl (i32.add (i32.mul (local.get $r) (i32.const 3)) (local.get $c)) (i32.const 3)))))
        (local.set $c (i32.add (local.get $c) (i32.const 1)))
        (br_if $cl (i32.lt_s (local.get $c) (i32.const 3))))
      (call $putc (i32.const 93))
      (if (i32.eq (local.get $r) (i32.const 2)) (then (call $putc (i32.const 93))))
      (call $putc (i32.const 10))
      (local.set $r (i32.add (local.get $r) (i32.const 1)))
      (br_if $rl (i32.lt_s (local.get $r) (i32.const 3))))
    (call $putc (i32.const 10)))

  (func (export "_start")
    ;; A = 1 2 3 / 4 1 6 / 7 8 9      B = 2 -1 0 / -1 2 -1 / 0 -1 2
    (f64.store (i32.const 1280) (f64.const 1))
    (f64.store (i32.const 1288) (f64.const 2))
    (f64.store (i32.const 1296) (f64.const 3))
    (f64.store (i32.const 1304) (f64.const 4))
    (f64.store (i32.const 1312) (f64.const 1))
    (f64.store (i32.const 1320) (f64.const 6))
    (f64.store (i32.const 1328) (f64.const 7))
    (f64.store (i32.const 1336) (f64.const 8))
    (f64.store (i32.const 1344) (f64.const 9))
    (f64.store (i32.const 1360) (f64.const 2))
    (f64.store (i32.const 1368) (f64.const -1))
    (f64.store (i32.const 1376) (f64.const 0))
    (f64.store (i32.const 1384) (f64.const -1))
    (f64.store (i32.const 1392) (f64.const 2))
    (f64.store (i32.const 1400) (f64.const -1))
    (f64.store (i32.const 1408) (f64.const 0))
    (f64.store (i32.const 1416) (f64.const -1))
    (f64.store (i32.const 1424) (f64.const 2))
    (call $inverse (i32.const 1280))
    (call $show (i32.const 64))
    (call $inverse (i32.const 1360))
    (call $show (i32.const 96))
    (call $flush))
)
