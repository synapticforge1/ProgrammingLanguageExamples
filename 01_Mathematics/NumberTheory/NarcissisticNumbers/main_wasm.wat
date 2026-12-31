;; Rosetta Code: Narcissistic decimal number - https://rosettacode.org/wiki/Narcissistic_decimal_number
;; Transliterated from main_py.py (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI for output. Digit counts are taken by dividing by 10 instead of converting to a string.
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7     iovec for fd_write      8..11  bytes-written result
  ;;   16..63   scratch for int->text   100.. the text "length "
  ;;   1024 power[10]   1100 dsum[9]   1200 count[10]   1300 out[10]   2048 results[1000]   (all i32)
  ;;   8192..   output buffer (flushed once at the end)
  (global $out (mut i32) (i32.const 8192))
  (global $power i32 (i32.const 1024))
  (global $dsum i32 (i32.const 1100))
  (global $count i32 (i32.const 1200))
  (global $digits i32 (i32.const 1300))
  (global $results i32 (i32.const 2048))
  (global $len (mut i32) (i32.const 0))
  (global $nres (mut i32) (i32.const 0))

  (data (i32.const 100) "length ")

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

  (func $put_header (param $n i32) (local $i i32)
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $i) (i32.const 7)))
        (call $putc (i32.load8_u (i32.add (i32.const 100) (local.get $i))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next)))
    (call $put_int (local.get $n))
    (call $putc (i32.const 58))
    (call $putc (i32.const 32)))

  (func $flush
    (i32.store (i32.const 0) (i32.const 8192))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 8192)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 8192)))

  ;; ---- array access (base address, index) ----
  (func $ld (param $base i32) (param $i i32) (result i32)
    (i32.load (i32.add (local.get $base) (i32.shl (local.get $i) (i32.const 2)))))

  (func $st (param $base i32) (param $i i32) (param $v i32)
    (i32.store (i32.add (local.get $base) (i32.shl (local.get $i) (i32.const 2))) (local.get $v)))

  ;; ---- the algorithm ----
  (func $check_perm (local $v i32) (local $c i32) (local $nd i32) (local $i i32)
    ;; clear out[]
    (block $cleared
      (loop $clr
        (br_if $cleared (i32.ge_u (local.get $i) (i32.const 10)))
        (call $st (global.get $digits) (local.get $i) (i32.const 0))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $clr)))
    (local.set $v (call $ld (global.get $dsum) (i32.const 0)))
    (loop $digit
      (local.set $c (i32.rem_u (local.get $v) (i32.const 10)))
      (local.set $v (i32.div_u (local.get $v) (i32.const 10)))
      (local.set $nd (i32.add (local.get $nd) (i32.const 1)))
      (call $st (global.get $digits) (local.get $c)
        (i32.add (call $ld (global.get $digits) (local.get $c)) (i32.const 1)))
      (if (i32.gt_u (call $ld (global.get $digits) (local.get $c))
                    (call $ld (global.get $count) (local.get $c)))
        (then (return)))
      (br_if $digit (i32.ne (local.get $v) (i32.const 0))))
    (if (i32.eq (local.get $nd) (global.get $len))
      (then
        (call $st (global.get $results) (global.get $nres) (call $ld (global.get $dsum) (i32.const 0)))
        (global.set $nres (i32.add (global.get $nres) (i32.const 1))))))

  (func $narc2 (param $pos i32) (param $d i32)
    (if (i32.eqz (local.get $pos))
      (then (call $check_perm) (return)))
    (loop $again
      (call $st (global.get $dsum) (i32.sub (local.get $pos) (i32.const 1))
        (i32.add (call $ld (global.get $dsum) (local.get $pos))
                 (call $ld (global.get $power) (local.get $d))))
      (call $st (global.get $count) (local.get $d)
        (i32.add (call $ld (global.get $count) (local.get $d)) (i32.const 1)))
      (call $narc2 (i32.sub (local.get $pos) (i32.const 1)) (local.get $d))
      (call $st (global.get $count) (local.get $d)
        (i32.sub (call $ld (global.get $count) (local.get $d)) (i32.const 1)))
      (if (i32.ne (local.get $d) (i32.const 0))
        (then
          (local.set $d (i32.sub (local.get $d) (i32.const 1)))
          (br $again)))))

  (func $show (param $n i32) (local $i i32) (local $j i32) (local $p i32) (local $key i32)
    (global.set $len (local.get $n))
    (global.set $nres (i32.const 0))
    ;; power[i] = i ** n
    (block $pdone
      (loop $pi
        (br_if $pdone (i32.ge_u (local.get $i) (i32.const 10)))
        (local.set $p (i32.const 1))
        (local.set $j (i32.const 0))
        (block $mdone
          (loop $mj
            (br_if $mdone (i32.ge_u (local.get $j) (local.get $n)))
            (local.set $p (i32.mul (local.get $p) (local.get $i)))
            (local.set $j (i32.add (local.get $j) (i32.const 1)))
            (br $mj)))
        (call $st (global.get $power) (local.get $i) (local.get $p))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $pi)))
    (call $st (global.get $dsum) (local.get $n) (i32.const 0))
    (call $narc2 (local.get $n) (i32.const 9))
    ;; insertion sort of results[0 .. nres)
    (local.set $i (i32.const 1))
    (block $sdone
      (loop $si
        (br_if $sdone (i32.ge_u (local.get $i) (global.get $nres)))
        (local.set $key (call $ld (global.get $results) (local.get $i)))
        (local.set $j (local.get $i))
        (block $idone
          (loop $sj
            (br_if $idone (i32.eqz (local.get $j)))
            (br_if $idone (i32.le_u (call $ld (global.get $results) (i32.sub (local.get $j) (i32.const 1)))
                                    (local.get $key)))
            (call $st (global.get $results) (local.get $j)
              (call $ld (global.get $results) (i32.sub (local.get $j) (i32.const 1))))
            (local.set $j (i32.sub (local.get $j) (i32.const 1)))
            (br $sj)))
        (call $st (global.get $results) (local.get $j) (local.get $key))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $si)))
    (call $put_header (local.get $n))
    (local.set $i (i32.const 0))
    (block $odone
      (loop $oi
        (br_if $odone (i32.ge_u (local.get $i) (global.get $nres)))
        (call $put_int (call $ld (global.get $results) (local.get $i)))
        (call $putc (i32.const 32))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $oi)))
    (call $putc (i32.const 10)))

  (func (export "_start") (local $i i32)
    (local.set $i (i32.const 1))
    (loop $lens
      (call $show (local.get $i))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $lens (i32.le_u (local.get $i) (i32.const 8))))
    (call $flush)))
