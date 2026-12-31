;; Rosetta Code: Isqrt (integer square root) of X - https://rosettacode.org/wiki/Isqrt_(integer_square_root)_of_X
;; Transliterated from main_c.c (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI for output. Run: wasmtime run main_wasm.wat  (or wat2wasm first)
;; WebAssembly has no big integer, so the numbers are a 256-bit unsigned integer: eight little-endian 32-bit limbs in
;; memory (7^73 needs 205 bits), with add, subtract, shift, multiply-by-small and divide-by-10 done limb by limb.
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7     iovec for fd_write      8..11  bytes-written result
  ;;   16..63   scratch for int->text
  ;;   1024 P (the number), 1056 Q, 1088 R (the root), 1120 Z, 1152 S, 1184 ONE, 1216 TMP: 32 bytes each
  ;;   2048..   decimal digits, least significant first
  ;;   8192..   text lines                16384.. output buffer (flushed once at the end)
  (global $out (mut i32) (i32.const 16384))
  (global $P i32 (i32.const 1024))
  (global $Q i32 (i32.const 1056))
  (global $R i32 (i32.const 1088))
  (global $Z i32 (i32.const 1120))
  (global $S i32 (i32.const 1152))
  (global $ONE i32 (i32.const 1184))
  (global $TMP i32 (i32.const 1216))

  (data (i32.const 8192) "The integer square root of integers from 0 to 65 are:\n")
  (data (i32.const 8246) "\nThe integer square roots of powers of 7 from 7^1 up to 7^73 are:\n")
  (data (i32.const 8312) "power                                    7 ^ power                                                 integer square root\n")
  (data (i32.const 8431) "----- --------------------------------------------------------------------------------- -----------------------------------------\n")

  ;; ---- output helpers ----
  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  (func $put_str (param $p i32) (param $n i32)
    (block $done
      (loop $next
        (br_if $done (i32.eqz (local.get $n)))
        (call $putc (i32.load8_u (local.get $p)))
        (local.set $p (i32.add (local.get $p) (i32.const 1)))
        (local.set $n (i32.sub (local.get $n) (i32.const 1)))
        (br $next))))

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
    (i32.store (i32.const 0) (i32.const 16384))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 16384)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 16384)))

  ;; ---- 256-bit unsigned integers (addresses of eight i32 limbs) ----
  (func $limb (param $a i32) (param $i i32) (result i32)
    (i32.load (i32.add (local.get $a) (i32.shl (local.get $i) (i32.const 2)))))

  (func $setlimb (param $a i32) (param $i i32) (param $v i32)
    (i32.store (i32.add (local.get $a) (i32.shl (local.get $i) (i32.const 2))) (local.get $v)))

  (func $set_small (param $a i32) (param $v i32) (local $i i32)
    (loop $l
      (call $setlimb (local.get $a) (local.get $i) (i32.const 0))
      (br_if $l (i32.lt_u (local.tee $i (i32.add (local.get $i) (i32.const 1))) (i32.const 8))))
    (call $setlimb (local.get $a) (i32.const 0) (local.get $v)))

  (func $copy (param $dst i32) (param $src i32) (local $i i32)
    (loop $l
      (call $setlimb (local.get $dst) (local.get $i) (call $limb (local.get $src) (local.get $i)))
      (br_if $l (i32.lt_u (local.tee $i (i32.add (local.get $i) (i32.const 1))) (i32.const 8)))))

  (func $cmp (param $a i32) (param $b i32) (result i32)
    (local $i i32) (local $x i32) (local $y i32)
    (local.set $i (i32.const 7))
    (loop $l
      (local.set $x (call $limb (local.get $a) (local.get $i)))
      (local.set $y (call $limb (local.get $b) (local.get $i)))
      (if (i32.ne (local.get $x) (local.get $y))
        (then (return (select (i32.const -1) (i32.const 1) (i32.lt_u (local.get $x) (local.get $y))))))
      (br_if $l (i32.ge_s (local.tee $i (i32.sub (local.get $i) (i32.const 1))) (i32.const 0))))
    (i32.const 0))

  (func $is_zero (param $a i32) (result i32)
    (local $i i32)
    (loop $l
      (if (call $limb (local.get $a) (local.get $i)) (then (return (i32.const 0))))
      (br_if $l (i32.lt_u (local.tee $i (i32.add (local.get $i) (i32.const 1))) (i32.const 8))))
    (i32.const 1))

  ;; dst = a + b (dst may be a or b)
  (func $add (param $dst i32) (param $a i32) (param $b i32)
    (local $i i32) (local $c i64) (local $s i64)
    (loop $l
      (local.set $s
        (i64.add
          (i64.add (i64.extend_i32_u (call $limb (local.get $a) (local.get $i)))
                   (i64.extend_i32_u (call $limb (local.get $b) (local.get $i))))
          (local.get $c)))
      (call $setlimb (local.get $dst) (local.get $i) (i32.wrap_i64 (local.get $s)))
      (local.set $c (i64.shr_u (local.get $s) (i64.const 32)))
      (br_if $l (i32.lt_u (local.tee $i (i32.add (local.get $i) (i32.const 1))) (i32.const 8)))))

  ;; dst = a - b, for a >= b (dst may be a)
  (func $sub (param $dst i32) (param $a i32) (param $b i32)
    (local $i i32) (local $borrow i64) (local $d i64)
    (loop $l
      (local.set $d
        (i64.sub
          (i64.sub (i64.extend_i32_u (call $limb (local.get $a) (local.get $i)))
                   (i64.extend_i32_u (call $limb (local.get $b) (local.get $i))))
          (local.get $borrow)))
      (call $setlimb (local.get $dst) (local.get $i) (i32.wrap_i64 (local.get $d)))
      (local.set $borrow (i64.shr_u (local.get $d) (i64.const 63)))
      (br_if $l (i32.lt_u (local.tee $i (i32.add (local.get $i) (i32.const 1))) (i32.const 8)))))

  ;; a <<= 2
  (func $shl2 (param $a i32)
    (local $i i32) (local $v i32) (local $c i32)
    (loop $l
      (local.set $v (call $limb (local.get $a) (local.get $i)))
      (call $setlimb (local.get $a) (local.get $i)
        (i32.or (i32.shl (local.get $v) (i32.const 2)) (local.get $c)))
      (local.set $c (i32.shr_u (local.get $v) (i32.const 30)))
      (br_if $l (i32.lt_u (local.tee $i (i32.add (local.get $i) (i32.const 1))) (i32.const 8)))))

  ;; a >>= k, for 0 < k < 32
  (func $shr (param $a i32) (param $k i32)
    (local $i i32) (local $hi i32)
    (loop $l
      (local.set $hi (i32.const 0))
      (if (i32.lt_u (i32.add (local.get $i) (i32.const 1)) (i32.const 8))
        (then (local.set $hi (call $limb (local.get $a) (i32.add (local.get $i) (i32.const 1))))))
      (call $setlimb (local.get $a) (local.get $i)
        (i32.or (i32.shr_u (call $limb (local.get $a) (local.get $i)) (local.get $k))
                (i32.shl (local.get $hi) (i32.sub (i32.const 32) (local.get $k)))))
      (br_if $l (i32.lt_u (local.tee $i (i32.add (local.get $i) (i32.const 1))) (i32.const 8)))))

  ;; a *= m
  (func $mul_small (param $a i32) (param $m i32)
    (local $i i32) (local $c i64) (local $p i64)
    (loop $l
      (local.set $p
        (i64.add
          (i64.mul (i64.extend_i32_u (call $limb (local.get $a) (local.get $i)))
                   (i64.extend_i32_u (local.get $m)))
          (local.get $c)))
      (call $setlimb (local.get $a) (local.get $i) (i32.wrap_i64 (local.get $p)))
      (local.set $c (i64.shr_u (local.get $p) (i64.const 32)))
      (br_if $l (i32.lt_u (local.tee $i (i32.add (local.get $i) (i32.const 1))) (i32.const 8)))))

  ;; a /= 10, returns the remainder
  (func $divmod10 (param $a i32) (result i32)
    (local $i i32) (local $rem i64) (local $cur i64)
    (local.set $i (i32.const 7))
    (loop $l
      (local.set $cur
        (i64.or (i64.shl (local.get $rem) (i64.const 32))
                (i64.extend_i32_u (call $limb (local.get $a) (local.get $i)))))
      (call $setlimb (local.get $a) (local.get $i) (i32.wrap_i64 (i64.div_u (local.get $cur) (i64.const 10))))
      (local.set $rem (i64.rem_u (local.get $cur) (i64.const 10)))
      (br_if $l (i32.ge_s (local.tee $i (i32.sub (local.get $i) (i32.const 1))) (i32.const 0))))
    (i32.wrap_i64 (local.get $rem)))

  ;; ---- the algorithm: the root of the number at $x goes to R ----
  (func $isqrt (param $x i32) (local $ok i32)
    (call $copy (global.get $Z) (local.get $x))
    (call $set_small (global.get $Q) (i32.const 1))
    (block $d1
      (loop $l1
        (br_if $d1 (i32.gt_s (call $cmp (global.get $Q) (global.get $Z)) (i32.const 0)))
        (call $shl2 (global.get $Q))
        (br $l1)))
    (call $set_small (global.get $R) (i32.const 0))
    (block $d2
      (loop $l2
        (br_if $d2 (i32.le_s (call $cmp (global.get $Q) (global.get $ONE)) (i32.const 0)))
        (call $shr (global.get $Q) (i32.const 2))
        (call $add (global.get $S) (global.get $R) (global.get $Q))            ;; t = z - r - q
        (local.set $ok (i32.ge_s (call $cmp (global.get $Z) (global.get $S)) (i32.const 0)))  ;; t >= 0
        (call $shr (global.get $R) (i32.const 1))
        (if (local.get $ok)
          (then
            (call $sub (global.get $Z) (global.get $Z) (global.get $S))
            (call $add (global.get $R) (global.get $R) (global.get $Q))))
        (br $l2))))

  ;; decimal text of a with commas, right-aligned in $width columns
  (func $put_commas (param $a i32) (param $width i32)
    (local $n i32) (local $len i32) (local $k i32)
    (call $copy (global.get $TMP) (local.get $a))
    (loop $dig
      (i32.store8 (i32.add (i32.const 2048) (local.get $n))
        (i32.add (i32.const 48) (call $divmod10 (global.get $TMP))))
      (local.set $n (i32.add (local.get $n) (i32.const 1)))
      (br_if $dig (i32.eqz (call $is_zero (global.get $TMP)))))
    (local.set $len
      (i32.add (local.get $n) (i32.div_u (i32.sub (local.get $n) (i32.const 1)) (i32.const 3))))
    (block $padded
      (loop $pad
        (br_if $padded (i32.ge_u (local.get $len) (local.get $width)))
        (call $putc (i32.const 32))
        (local.set $len (i32.add (local.get $len) (i32.const 1)))
        (br $pad)))
    (local.set $k (i32.sub (local.get $n) (i32.const 1)))
    (loop $emit
      (call $putc (i32.load8_u (i32.add (i32.const 2048) (local.get $k))))
      (if (i32.and (i32.gt_u (local.get $k) (i32.const 0))
                   (i32.eqz (i32.rem_u (local.get $k) (i32.const 3))))
        (then (call $putc (i32.const 44))))
      (br_if $emit (i32.ge_s (local.tee $k (i32.sub (local.get $k) (i32.const 1))) (i32.const 0)))))

  (func $main (export "_start") (local $i i32)
    (call $set_small (global.get $ONE) (i32.const 1))
    (call $put_str (i32.const 8192) (i32.const 54))
    (loop $small
      (call $set_small (global.get $P) (local.get $i))
      (call $isqrt (global.get $P))
      (call $put_int (call $limb (global.get $R) (i32.const 0)))
      (call $putc (i32.const 32))
      (br_if $small (i32.le_u (local.tee $i (i32.add (local.get $i) (i32.const 1))) (i32.const 65))))
    (call $putc (i32.const 10))
    (call $put_str (i32.const 8246) (i32.const 66))
    (call $put_str (i32.const 8312) (i32.const 119))
    (call $put_str (i32.const 8431) (i32.const 130))
    (call $set_small (global.get $P) (i32.const 7))
    (local.set $i (i32.const 1))
    (loop $big
      (if (i32.lt_u (local.get $i) (i32.const 10)) (then (call $putc (i32.const 32))))
      (call $put_int (local.get $i))
      (call $putc (i32.const 32))
      (call $put_commas (global.get $P) (i32.const 84))
      (call $putc (i32.const 32)) (call $putc (i32.const 32)) (call $putc (i32.const 32))
      (call $isqrt (global.get $P))
      (call $put_commas (global.get $R) (i32.const 41))
      (call $putc (i32.const 10))
      (call $mul_small (global.get $P) (i32.const 49))
      (br_if $big (i32.le_u (local.tee $i (i32.add (local.get $i) (i32.const 2))) (i32.const 73))))
    (call $flush))
)
