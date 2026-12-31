;; Rosetta Code: Zeckendorf arithmetic - https://rosettacode.org/wiki/Zeckendorf_arithmetic
;; Transliterated from main_go.go (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI for output. Run: wasmtime run main_wasm.wat  (or wat2wasm first)
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout (a Zeckendorf is two i32 values: dVal at +0, dLen at +4):
  ;;   0..7     iovec for fd_write      8..11  bytes-written result
  ;;   16 $g    24 $rhs    32 $na    40 $nb    48 $nr    56 $nt
  ;;   256..    the input numbers and titles, each ending in a 0 byte
  ;;   4096..   output buffer (flushed once at the end)
  (global $out (mut i32) (i32.const 4096))
  (global $g i32 (i32.const 16))
  (global $rhs i32 (i32.const 24))
  (global $na i32 (i32.const 32))
  (global $nb i32 (i32.const 40))
  (global $nr i32 (i32.const 48))
  (global $nt i32 (i32.const 56))

  (data (i32.const 256) "10\00")
  (data (i32.const 272) "101\00")
  (data (i32.const 288) "1000\00")
  (data (i32.const 304) "1001\00")
  (data (i32.const 320) "10101\00")
  (data (i32.const 336) "101010\00")
  (data (i32.const 352) "1010101\00")
  (data (i32.const 368) "10101010\00")
  (data (i32.const 384) "Addition:\0a\00")
  (data (i32.const 400) "\0aSubtraction:\0a\00")
  (data (i32.const 432) "\0aMultiplication:\0a\00")

  ;; ---- output helpers ----
  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  (func $put_str (param $s i32)
    (block $done
      (loop $next
        (br_if $done (i32.eqz (i32.load8_u (local.get $s))))
        (call $putc (i32.load8_u (local.get $s)))
        (local.set $s (i32.add (local.get $s) (i32.const 1)))
        (br $next))))

  (func $flush
    (i32.store (i32.const 0) (i32.const 4096))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 4096)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 4096)))

  ;; ---- field access ----
  (func $val (param $z i32) (result i32) (i32.load (local.get $z)))
  (func $len (param $z i32) (result i32) (i32.load offset=4 (local.get $z)))
  (func $set_val (param $z i32) (param $v i32) (i32.store (local.get $z) (local.get $v)))
  (func $set_len (param $z i32) (param $v i32) (i32.store offset=4 (local.get $z) (local.get $v)))

  (func $copy (param $to i32) (param $from i32)
    (i64.store (local.get $to) (i64.load (local.get $from))))

  ;; (z.dVal >> pos) & mask
  (func $bits (param $z i32) (param $pos i32) (param $mask i32) (result i32)
    (i32.and (i32.shr_u (call $val (local.get $z)) (local.get $pos)) (local.get $mask)))

  ;; z.dVal += 1 << pos
  (func $add_bit (param $z i32) (param $pos i32)
    (call $set_val (local.get $z)
      (i32.add (call $val (local.get $z)) (i32.shl (i32.const 1) (local.get $pos)))))

  ;; z.dVal &= ~(mask << pos)
  (func $clear (param $z i32) (param $pos i32) (param $mask i32)
    (call $set_val (local.get $z)
      (i32.and (call $val (local.get $z))
               (i32.xor (i32.shl (local.get $mask) (local.get $pos)) (i32.const -1)))))

  ;; ---- the algorithm ----
  (func $new_zeck (param $z i32) (param $x i32) (local $v i32) (local $n i32)
    (block $done
      (loop $next
        (br_if $done (i32.eqz (i32.load8_u (i32.add (local.get $x) (local.get $n)))))
        (local.set $v
          (i32.add (i32.shl (local.get $v) (i32.const 1))
                   (i32.sub (i32.load8_u (i32.add (local.get $x) (local.get $n))) (i32.const 48))))
        (local.set $n (i32.add (local.get $n) (i32.const 1)))
        (br $next)))
    (call $set_val (local.get $z) (local.get $v))
    (call $set_len (local.get $z)
      (i32.div_s (i32.sub (local.get $n) (i32.const 1)) (i32.const 2))))

  (func $a (param $z i32) (param $i i32) (local $j i32)
    (loop $next
      (if (i32.lt_s (call $len (local.get $z)) (local.get $i))
        (then (call $set_len (local.get $z) (local.get $i))))
      (local.set $j (call $bits (local.get $z) (i32.shl (local.get $i) (i32.const 1)) (i32.const 3)))
      (if (i32.lt_u (local.get $j) (i32.const 2))
        (then (return)))
      (if (i32.eq (local.get $j) (i32.const 2))
        (then
          (if (call $bits (local.get $z)
                (i32.shl (i32.add (local.get $i) (i32.const 1)) (i32.const 1)) (i32.const 1))
            (then
              (call $add_bit (local.get $z)
                (i32.add (i32.shl (local.get $i) (i32.const 1)) (i32.const 1)))))
          (return)))
      (call $clear (local.get $z) (i32.shl (local.get $i) (i32.const 1)) (i32.const 3))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (call $b (local.get $z) (i32.shl (local.get $i) (i32.const 1)))
      (br $next)))

  (func $b (param $z i32) (param $pos i32)
    (if (i32.eqz (local.get $pos))
      (then
        (call $inc (local.get $z))
        (return)))
    (if (i32.eqz (call $bits (local.get $z) (local.get $pos) (i32.const 1)))
      (then
        (call $add_bit (local.get $z) (local.get $pos))
        (call $a (local.get $z) (i32.div_s (local.get $pos) (i32.const 2)))
        (if (i32.gt_s (local.get $pos) (i32.const 1))
          (then
            (call $a (local.get $z)
              (i32.sub (i32.div_s (local.get $pos) (i32.const 2)) (i32.const 1))))))
      (else
        (call $clear (local.get $z) (local.get $pos) (i32.const 1))
        (call $b (local.get $z) (i32.add (local.get $pos) (i32.const 1)))
        (call $b (local.get $z)
          (i32.sub (local.get $pos)
            (select (i32.const 2) (i32.const 1) (i32.gt_s (local.get $pos) (i32.const 1))))))))

  (func $c (param $z i32) (param $pos i32)
    (if (call $bits (local.get $z) (local.get $pos) (i32.const 1))
      (then
        (call $clear (local.get $z) (local.get $pos) (i32.const 1))
        (return)))
    (call $c (local.get $z) (i32.add (local.get $pos) (i32.const 1)))
    (if (i32.gt_s (local.get $pos) (i32.const 0))
      (then (call $b (local.get $z) (i32.sub (local.get $pos) (i32.const 1))))
      (else (call $inc (local.get $z)))))

  (func $inc (param $z i32)
    (call $set_val (local.get $z) (i32.add (call $val (local.get $z)) (i32.const 1)))
    (call $a (local.get $z) (i32.const 0)))

  (func $plus_assign (param $z1 i32) (param $z2 i32) (local $gn i32)
    (block $done
      (loop $next
        (br_if $done (i32.ge_s (local.get $gn)
          (i32.shl (i32.add (call $len (local.get $z2)) (i32.const 1)) (i32.const 1))))
        (if (call $bits (local.get $z2) (local.get $gn) (i32.const 1))
          (then (call $b (local.get $z1) (local.get $gn))))
        (local.set $gn (i32.add (local.get $gn) (i32.const 1)))
        (br $next))))

  (func $minus_assign (param $z1 i32) (param $z2 i32) (local $gn i32)
    (block $done
      (loop $next
        (br_if $done (i32.ge_s (local.get $gn)
          (i32.shl (i32.add (call $len (local.get $z2)) (i32.const 1)) (i32.const 1))))
        (if (call $bits (local.get $z2) (local.get $gn) (i32.const 1))
          (then (call $c (local.get $z1) (local.get $gn))))
        (local.set $gn (i32.add (local.get $gn) (i32.const 1)))
        (br $next)))
    (block $trimmed
      (loop $trim
        (br_if $trimmed (i32.le_s (call $len (local.get $z1)) (i32.const 0)))
        (br_if $trimmed
          (call $bits (local.get $z1) (i32.shl (call $len (local.get $z1)) (i32.const 1)) (i32.const 3)))
        (call $set_len (local.get $z1) (i32.sub (call $len (local.get $z1)) (i32.const 1)))
        (br $trim))))

  (func $times_assign (param $z1 i32) (param $z2 i32) (local $i i32)
    (call $copy (global.get $na) (local.get $z2))
    (call $copy (global.get $nb) (local.get $z2))
    (i64.store (global.get $nr) (i64.const 0))
    (block $done
      (loop $next
        (br_if $done (i32.gt_s (local.get $i)
          (i32.shl (i32.add (call $len (local.get $z1)) (i32.const 1)) (i32.const 1))))
        (if (call $bits (local.get $z1) (local.get $i) (i32.const 1))
          (then (call $plus_assign (global.get $nr) (global.get $nb))))
        (call $copy (global.get $nt) (global.get $nb))
        (call $plus_assign (global.get $nb) (global.get $na))
        (call $copy (global.get $na) (global.get $nt))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next)))
    (call $copy (local.get $z1) (global.get $nr)))

  ;; Prints z and a newline: the top digit pair without its leading zero, then the other pairs.
  (func $show (param $z i32) (local $i i32) (local $d i32)
    (if (i32.eqz (call $val (local.get $z)))
      (then
        (call $putc (i32.const 48))
        (call $putc (i32.const 10))
        (return)))
    (local.set $i (call $len (local.get $z)))
    (local.set $d (call $bits (local.get $z) (i32.shl (local.get $i) (i32.const 1)) (i32.const 3)))
    (if (i32.eq (local.get $d) (i32.const 2))
      (then
        (call $putc (i32.const 49))
        (call $putc (i32.const 48))))
    (if (i32.eq (local.get $d) (i32.const 1))
      (then (call $putc (i32.const 49))))
    (block $done
      (loop $next
        (local.set $i (i32.sub (local.get $i) (i32.const 1)))
        (br_if $done (i32.lt_s (local.get $i) (i32.const 0)))
        (local.set $d (call $bits (local.get $z) (i32.shl (local.get $i) (i32.const 1)) (i32.const 3)))
        (call $putc (i32.add (i32.const 48) (i32.shr_u (local.get $d) (i32.const 1))))
        (call $putc (i32.add (i32.const 48) (i32.and (local.get $d) (i32.const 1))))
        (br $next)))
    (call $putc (i32.const 10)))

  ;; g += x, g -= x and g *= x for a number given as text; each prints the result
  (func $plus (param $x i32)
    (call $new_zeck (global.get $rhs) (local.get $x))
    (call $plus_assign (global.get $g) (global.get $rhs))
    (call $show (global.get $g)))

  (func $minus (param $x i32)
    (call $new_zeck (global.get $rhs) (local.get $x))
    (call $minus_assign (global.get $g) (global.get $rhs))
    (call $show (global.get $g)))

  (func $times (param $x i32)
    (call $new_zeck (global.get $rhs) (local.get $x))
    (call $times_assign (global.get $g) (global.get $rhs))
    (call $show (global.get $g)))

  (func (export "_start")
    (call $put_str (i32.const 384))                         ;; Addition:
    (call $new_zeck (global.get $g) (i32.const 256))        ;; 10
    (call $plus (i32.const 256))                            ;; + 10
    (call $plus (i32.const 256))                            ;; + 10
    (call $plus (i32.const 304))                            ;; + 1001
    (call $plus (i32.const 288))                            ;; + 1000
    (call $plus (i32.const 320))                            ;; + 10101

    (call $put_str (i32.const 400))                         ;; Subtraction:
    (call $new_zeck (global.get $g) (i32.const 288))        ;; 1000
    (call $minus (i32.const 272))                           ;; - 101
    (call $new_zeck (global.get $g) (i32.const 368))        ;; 10101010
    (call $minus (i32.const 352))                           ;; - 1010101

    (call $put_str (i32.const 432))                         ;; Multiplication:
    (call $new_zeck (global.get $g) (i32.const 304))        ;; 1001
    (call $times (i32.const 272))                           ;; * 101
    (call $new_zeck (global.get $g) (i32.const 336))        ;; 101010
    (call $plus (i32.const 272))                            ;; + 101
    (call $flush)))
