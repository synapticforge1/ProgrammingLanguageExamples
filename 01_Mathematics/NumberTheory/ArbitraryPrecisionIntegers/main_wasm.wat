;; Rosetta Code: Arbitrary-precision integers (included) - https://rosettacode.org/wiki/Arbitrary-precision_integers_(included)
;; Transliterated from main_py.py (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly has no big integer, so the power is a small digit-array integer: little-endian limbs of base 10^9 (u32), and
;; 5^(4^(3^2)) = 5^(2^18) is 18 squarings of 5 (schoolbook, u64 products). Memory map: 0x10000 and 0x30000 hold the two limb
;; arrays (ping-pong), 0x50000 the decimal digits, 0x90000 the output line.
(module
  (import "wasi_snapshot_preview1" "fd_write" (func $fd_write (param i32 i32 i32 i32) (result i32)))
  (memory (export "memory") 11)
  (data (i32.const 1024) "5**4**3**2 = ")
  (data (i32.const 1040) "...")
  (data (i32.const 1048) " and has ")
  (data (i32.const 1064) " digits\n")

  (global $op (mut i32) (i32.const 0x90000))   ;; output write position
  (global $sp (mut i32) (i32.const 0x50000))   ;; digit string write position

  ;; r = a * a for n limbs; returns the limb count of r (leading zero limbs dropped)
  (func $square (param $a i32) (param $r i32) (param $n i32) (result i32)
    (local $i i32) (local $j i32) (local $carry i64) (local $ai i64) (local $cur i64) (local $p i32) (local $len i32)
    (local.set $len (i32.shl (local.get $n) (i32.const 1)))
    (local.set $i (i32.const 0))
    (block $zd (loop $z
      (br_if $zd (i32.ge_u (local.get $i) (local.get $len)))
      (i32.store (i32.add (local.get $r) (i32.shl (local.get $i) (i32.const 2))) (i32.const 0))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br $z)))
    (local.set $i (i32.const 0))
    (block $od (loop $outer
      (br_if $od (i32.ge_u (local.get $i) (local.get $n)))
      (local.set $carry (i64.const 0))
      (local.set $ai (i64.extend_i32_u (i32.load (i32.add (local.get $a) (i32.shl (local.get $i) (i32.const 2))))))
      (local.set $j (i32.const 0))
      (block $id (loop $inner
        (br_if $id (i32.ge_u (local.get $j) (local.get $n)))
        (local.set $p (i32.add (local.get $r) (i32.shl (i32.add (local.get $i) (local.get $j)) (i32.const 2))))
        (local.set $cur
          (i64.add
            (i64.add
              (i64.extend_i32_u (i32.load (local.get $p)))
              (i64.mul (local.get $ai)
                       (i64.extend_i32_u (i32.load (i32.add (local.get $a) (i32.shl (local.get $j) (i32.const 2)))))))
            (local.get $carry)))
        (i32.store (local.get $p) (i32.wrap_i64 (i64.rem_u (local.get $cur) (i64.const 1000000000))))
        (local.set $carry (i64.div_u (local.get $cur) (i64.const 1000000000)))
        (local.set $j (i32.add (local.get $j) (i32.const 1)))
        (br $inner)))
      (i32.store (i32.add (local.get $r) (i32.shl (i32.add (local.get $i) (local.get $n)) (i32.const 2)))
                 (i32.wrap_i64 (local.get $carry)))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br $outer)))
    ;; drop leading zero limbs
    (block $td (loop $trim
      (br_if $td (i32.le_u (local.get $len) (i32.const 1)))
      (br_if $td (i32.load (i32.add (local.get $r) (i32.shl (i32.sub (local.get $len) (i32.const 1)) (i32.const 2)))))
      (local.set $len (i32.sub (local.get $len) (i32.const 1)))
      (br $trim)))
    (local.get $len))

  ;; number of decimal digits of v (v > 0)
  (func $ndigits (param $v i32) (result i32)
    (local $n i32)
    (block $d (loop $l
      (br_if $d (i32.eqz (local.get $v)))
      (local.set $v (i32.div_u (local.get $v) (i32.const 10)))
      (local.set $n (i32.add (local.get $n) (i32.const 1)))
      (br $l)))
    (local.get $n))

  ;; write v as exactly w digits (zero padded) at address dst
  (func $put_digits (param $dst i32) (param $v i32) (param $w i32)
    (block $d (loop $l
      (br_if $d (i32.eqz (local.get $w)))
      (local.set $w (i32.sub (local.get $w) (i32.const 1)))
      (i32.store8 (i32.add (local.get $dst) (local.get $w))
                  (i32.add (i32.const 48) (i32.rem_u (local.get $v) (i32.const 10))))
      (local.set $v (i32.div_u (local.get $v) (i32.const 10)))
      (br $l))))

  ;; append n bytes from src to the output line
  (func $emit (param $src i32) (param $n i32)
    (local $k i32)
    (block $d (loop $l
      (br_if $d (i32.ge_u (local.get $k) (local.get $n)))
      (i32.store8 (i32.add (global.get $op) (local.get $k)) (i32.load8_u (i32.add (local.get $src) (local.get $k))))
      (local.set $k (i32.add (local.get $k) (i32.const 1)))
      (br $l)))
    (global.set $op (i32.add (global.get $op) (local.get $n))))

  (func $main (export "_start")
    (local $src i32) (local $dst i32) (local $n i32) (local $t i32) (local $k i32) (local $w i32) (local $slen i32)
    (local.set $src (i32.const 0x10000))
    (local.set $dst (i32.const 0x30000))
    (i32.store (local.get $src) (i32.const 5))
    (local.set $n (i32.const 1))
    (local.set $k (i32.const 0))
    (block $d (loop $l
      (br_if $d (i32.ge_u (local.get $k) (i32.const 18)))
      (local.set $n (call $square (local.get $src) (local.get $dst) (local.get $n)))
      (local.set $t (local.get $src))
      (local.set $src (local.get $dst))
      (local.set $dst (local.get $t))
      (local.set $k (i32.add (local.get $k) (i32.const 1)))
      (br $l)))
    ;; decimal string: the top limb unpadded, the rest 9 digits each
    (local.set $t (i32.load (i32.add (local.get $src) (i32.shl (i32.sub (local.get $n) (i32.const 1)) (i32.const 2)))))
    (local.set $w (call $ndigits (local.get $t)))
    (call $put_digits (global.get $sp) (local.get $t) (local.get $w))
    (global.set $sp (i32.add (global.get $sp) (local.get $w)))
    (local.set $k (i32.sub (local.get $n) (i32.const 2)))
    (block $d2 (loop $l2
      (br_if $d2 (i32.lt_s (local.get $k) (i32.const 0)))
      (call $put_digits (global.get $sp)
        (i32.load (i32.add (local.get $src) (i32.shl (local.get $k) (i32.const 2)))) (i32.const 9))
      (global.set $sp (i32.add (global.get $sp) (i32.const 9)))
      (local.set $k (i32.sub (local.get $k) (i32.const 1)))
      (br $l2)))
    (local.set $slen (i32.sub (global.get $sp) (i32.const 0x50000)))
    ;; "5**4**3**2 = " first20 "..." last20 " and has " N " digits\n"
    (call $emit (i32.const 1024) (i32.const 13))
    (call $emit (i32.const 0x50000) (i32.const 20))
    (call $emit (i32.const 1040) (i32.const 3))
    (call $emit (i32.sub (global.get $sp) (i32.const 20)) (i32.const 20))
    (call $emit (i32.const 1048) (i32.const 9))
    (local.set $w (call $ndigits (local.get $slen)))
    (call $put_digits (global.get $op) (local.get $slen) (local.get $w))
    (global.set $op (i32.add (global.get $op) (local.get $w)))
    (call $emit (i32.const 1064) (i32.const 8))
    (i32.store (i32.const 512) (i32.const 0x90000))
    (i32.store (i32.const 516) (i32.sub (global.get $op) (i32.const 0x90000)))
    (drop (call $fd_write (i32.const 1) (i32.const 512) (i32.const 1) (i32.const 520))))
)
