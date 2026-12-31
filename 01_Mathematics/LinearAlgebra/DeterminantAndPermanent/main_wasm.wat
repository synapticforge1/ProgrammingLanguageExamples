;; Rosetta Code: Determinant and permanent - https://rosettacode.org/wiki/Determinant_and_permanent
;; Transliterated from main_py.py (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI for output. Johnson-Trotter permutations as in main_py.py; the products and sums are f64.
;; Every result is a whole number (the entries are small integers), so $put_f64 prints the integer part and ".0", as Python prints these floats.
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7     iovec for fd_write      8..11  bytes-written result
  ;;   16..63   scratch for int->text
  ;;   1024 p, 1040 q, 1056 d (i32 x n)   2048 perms (n! rows of n i32)   2560 signs (n! i32)
  ;;   3072..   text   8192.. the matrices as i32 (m1 1 value, m2 4, m3 9, m4 16), row by row
  ;;   4096..   output buffer (flushed once at the end)
  (global $out (mut i32) (i32.const 4096))
  (global $n (mut i32) (i32.const 0))
  (global $sign (mut i32) (i32.const 1))
  (global $count (mut i32) (i32.const 0))

  (data (i32.const 3072) "m")
  (data (i32.const 3073) " -> \0a")
  (data (i32.const 3080) "  determinant = ")
  (data (i32.const 3104) "  permanent   = ")
  (data (i32.const 3136) ".0\0a")
  ;; 1 | 1 2 3 4 | 2 9 4 7 5 3 6 1 8 | 1 2 3 4 4 5 6 7 7 8 9 10 10 11 12 13
  (data (i32.const 8192) "\01\00\00\00\01\00\00\00\02\00\00\00\03\00\00\00\04\00\00\00\02\00\00\00\09\00\00\00\04\00\00\00\07\00\00\00\05\00\00\00\03\00\00\00\06\00\00\00\01\00\00\00\08\00\00\00\01\00\00\00\02\00\00\00\03\00\00\00\04\00\00\00\04\00\00\00\05\00\00\00\06\00\00\00\07\00\00\00\07\00\00\00\08\00\00\00\09\00\00\00\0a\00\00\00\0a\00\00\00\0b\00\00\00\0c\00\00\00\0d\00\00\00")

  ;; ---- output helpers ----
  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  (func $put_str (param $ptr i32) (param $len i32) (local $i i32)
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $i) (local.get $len)))
        (call $putc (i32.load8_u (i32.add (local.get $ptr) (local.get $i))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next))))

  (func $put_int (param $v i32) (local $p i32)
    (if (i32.lt_s (local.get $v) (i32.const 0))
      (then
        (call $putc (i32.const 45)) ;; -
        (local.set $v (i32.sub (i32.const 0) (local.get $v)))))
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

  ;; a whole-number f64: the integer, then ".0\n"
  (func $put_f64 (param $x f64)
    (call $put_int (i32.trunc_f64_s (local.get $x)))
    (call $put_str (i32.const 3136) (i32.const 3)))

  (func $flush
    (i32.store (i32.const 0) (i32.const 4096))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 4096)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 4096)))

  ;; ---- i32 arrays: base address, index ----
  (func $geti (param $base i32) (param $i i32) (result i32)
    (i32.load (i32.add (local.get $base) (i32.shl (local.get $i) (i32.const 2)))))

  (func $seti (param $base i32) (param $i i32) (param $v i32)
    (i32.store (i32.add (local.get $base) (i32.shl (local.get $i) (i32.const 2))) (local.get $v)))

  ;; ---- Johnson-Trotter: p = 1024, q = 1040, d = 1056 ----
  (func $save (local $j i32)
    (block $done
      (loop $next
        (br_if $done (i32.ge_s (local.get $j) (global.get $n)))
        (call $seti (i32.const 2048)
          (i32.add (i32.mul (global.get $count) (global.get $n)) (local.get $j))
          (call $geti (i32.const 1024) (local.get $j)))
        (local.set $j (i32.add (local.get $j) (i32.const 1)))
        (br $next)))
    (call $seti (i32.const 2560) (global.get $count) (global.get $sign))
    (global.set $count (i32.add (global.get $count) (i32.const 1)))
    (global.set $sign (i32.sub (i32.const 0) (global.get $sign))))

  (func $permute (param $k i32) (local $i i32) (local $qk i32) (local $dk i32) (local $z i32)
    (if (i32.ge_s (local.get $k) (global.get $n))
      (then
        (call $save)
        (return)))
    (call $permute (i32.add (local.get $k) (i32.const 1)))
    (block $done
      (loop $next
        (br_if $done (i32.ge_s (local.get $i) (local.get $k)))
        (local.set $qk (call $geti (i32.const 1040) (local.get $k)))
        (local.set $dk (call $geti (i32.const 1056) (local.get $k)))
        (local.set $z (call $geti (i32.const 1024) (i32.add (local.get $qk) (local.get $dk))))
        (call $seti (i32.const 1024) (local.get $qk) (local.get $z))
        (call $seti (i32.const 1024) (i32.add (local.get $qk) (local.get $dk)) (local.get $k))
        (call $seti (i32.const 1040) (local.get $z) (local.get $qk))
        (call $seti (i32.const 1040) (local.get $k) (i32.add (local.get $qk) (local.get $dk)))
        (call $permute (i32.add (local.get $k) (i32.const 1)))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next)))
    (call $seti (i32.const 1056) (local.get $k)
      (i32.sub (i32.const 0) (call $geti (i32.const 1056) (local.get $k)))))

  (func $johnson_trotter (param $n i32) (local $i i32)
    (global.set $n (local.get $n))
    (global.set $sign (i32.const 1))
    (global.set $count (i32.const 0))
    (block $done
      (loop $next
        (br_if $done (i32.ge_s (local.get $i) (local.get $n)))
        (call $seti (i32.const 1024) (local.get $i) (local.get $i))
        (call $seti (i32.const 1040) (local.get $i) (local.get $i))
        (call $seti (i32.const 1056) (local.get $i) (i32.const -1))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next)))
    (call $permute (i32.const 0)))

  ;; product over j of m[j][perms[row][j]], m at byte address $m (n x n i32), as f64
  (func $prod (param $m i32) (param $row i32) (result f64) (local $j i32) (local $r f64)
    (local.set $r (f64.const 1))
    (block $done
      (loop $next
        (br_if $done (i32.ge_s (local.get $j) (global.get $n)))
        (local.set $r (f64.mul (local.get $r)
          (f64.convert_i32_s
            (call $geti (local.get $m)
              (i32.add (i32.mul (local.get $j) (global.get $n))
                (call $geti (i32.const 2048)
                  (i32.add (i32.mul (local.get $row) (global.get $n)) (local.get $j))))))))
        (local.set $j (i32.add (local.get $j) (i32.const 1)))
        (br $next)))
    (local.get $r))

  (func $determinant (param $m i32) (param $n i32) (result f64) (local $i i32) (local $sum f64)
    (call $johnson_trotter (local.get $n))
    (block $done
      (loop $next
        (br_if $done (i32.ge_s (local.get $i) (global.get $count)))
        (local.set $sum (f64.add (local.get $sum)
          (f64.mul (f64.convert_i32_s (call $geti (i32.const 2560) (local.get $i)))
                   (call $prod (local.get $m) (local.get $i)))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next)))
    (local.get $sum))

  (func $permanent (param $m i32) (param $n i32) (result f64) (local $i i32) (local $sum f64)
    (call $johnson_trotter (local.get $n))
    (block $done
      (loop $next
        (br_if $done (i32.ge_s (local.get $i) (global.get $count)))
        (local.set $sum (f64.add (local.get $sum) (call $prod (local.get $m) (local.get $i))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next)))
    (local.get $sum))

  (func $show (param $m i32) (param $n i32)
    (call $put_str (i32.const 3072) (i32.const 1))
    (call $put_int (local.get $n))
    (call $put_str (i32.const 3073) (i32.const 5))
    (call $put_str (i32.const 3080) (i32.const 16))
    (call $put_f64 (call $determinant (local.get $m) (local.get $n)))
    (call $put_str (i32.const 3104) (i32.const 16))
    (call $put_f64 (call $permanent (local.get $m) (local.get $n)))
    (call $putc (i32.const 10)))

  (func (export "_start")
    (call $show (i32.const 8192) (i32.const 1))
    (call $show (i32.const 8196) (i32.const 2))
    (call $show (i32.const 8212) (i32.const 3))
    (call $show (i32.const 8248) (i32.const 4))
    (call $flush)))
