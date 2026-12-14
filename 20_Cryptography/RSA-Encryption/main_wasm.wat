;; Rosetta Code: RSA code - https://rosettacode.org/wiki/RSA_code
;; Transliterated from main_c.c (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; Hand-written big-number arithmetic: a 192-bit unsigned number is 6 x 32-bit limbs (little-endian) in memory, with
;; add, subtract, compare, multiply and divide by a small number, and modular multiplication by double-and-add
;; (n is 143 bits, so every sum stays below 2^144). Output goes through WASI fd_write.
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout (each big number takes 32 bytes, 24 used):
  ;;   0..7 iovec, 8..11 bytes written
  ;;   64 n, 96 e, 128 d, 160 plain text, 192 cipher text, 224 decrypted text
  ;;   256 R (mulmod), 288 T (addmod), 320 B, 352 EX, 384 RES (powmod), 416 TMP (printing)
  ;;   1100 message, 1200 hex digits, 1300.. labels, 1400 n, 1450 e, 1460 d (decimal, zero-terminated)
  ;;   3000..3100 digit buffer, 3200..3300 text buffer, 4096.. output buffer (flushed once at the end)
  (global $out (mut i32) (i32.const 4096))

  (data (i32.const 1100) "Rosetta Code!")
  (data (i32.const 1200) "0123456789abcdef")
  (data (i32.const 1300) "message")
  (data (i32.const 1310) "hex data")
  (data (i32.const 1320) "plain text integer")
  (data (i32.const 1344) "encrypted text integer")
  (data (i32.const 1370) "decrypted text integer")
  (data (i32.const 1400) "9516311845790656153499716760847001433441357\00")
  (data (i32.const 1450) "65537\00")
  (data (i32.const 1460) "5617843187844953170308463622230283376298685\00")

  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  (func $put_bytes (param $p i32) (param $len i32) (local $i i32)
    (loop $next
      (if (i32.lt_u (local.get $i) (local.get $len))
        (then
          (call $putc (i32.load8_u (i32.add (local.get $p) (local.get $i))))
          (local.set $i (i32.add (local.get $i) (i32.const 1)))
          (br $next)))))

  (func $flush
    (i32.store (i32.const 0) (i32.const 4096))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 4096)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 4096)))

  ;; label, padded to 24 columns, then a space
  (func $label (param $p i32) (param $len i32) (local $i i32)
    (call $put_bytes (local.get $p) (local.get $len))
    (local.set $i (local.get $len))
    (loop $pad
      (if (i32.lt_u (local.get $i) (i32.const 24))
        (then
          (call $putc (i32.const 32))
          (local.set $i (i32.add (local.get $i) (i32.const 1)))
          (br $pad))))
    (call $putc (i32.const 32)))

  ;; ---- big numbers ----
  (func $limb (param $x i32) (param $i i32) (result i32)
    (i32.load (i32.add (local.get $x) (i32.shl (local.get $i) (i32.const 2)))))
  (func $set_limb (param $x i32) (param $i i32) (param $v i32)
    (i32.store (i32.add (local.get $x) (i32.shl (local.get $i) (i32.const 2))) (local.get $v)))

  (func $zero (param $x i32) (local $i i32)
    (loop $l
      (call $set_limb (local.get $x) (local.get $i) (i32.const 0))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $l (i32.lt_u (local.get $i) (i32.const 6)))))

  (func $copy (param $dst i32) (param $src i32) (local $i i32)
    (loop $l
      (call $set_limb (local.get $dst) (local.get $i) (call $limb (local.get $src) (local.get $i)))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $l (i32.lt_u (local.get $i) (i32.const 6)))))

  ;; x = x * m + a
  (func $mul_small_add (param $x i32) (param $m i32) (param $a i32)
    (local $i i32) (local $carry i64) (local $t i64)
    (local.set $carry (i64.extend_i32_u (local.get $a)))
    (loop $l
      (local.set $t
        (i64.add
          (i64.mul (i64.extend_i32_u (call $limb (local.get $x) (local.get $i))) (i64.extend_i32_u (local.get $m)))
          (local.get $carry)))
      (call $set_limb (local.get $x) (local.get $i) (i32.wrap_i64 (local.get $t)))
      (local.set $carry (i64.shr_u (local.get $t) (i64.const 32)))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $l (i32.lt_u (local.get $i) (i32.const 6)))))

  ;; x = x / m, returns the remainder
  (func $div_small (param $x i32) (param $m i32) (result i32)
    (local $i i32) (local $rem i64) (local $t i64) (local $m64 i64)
    (local.set $m64 (i64.extend_i32_u (local.get $m)))
    (local.set $i (i32.const 5))
    (loop $l
      (local.set $t
        (i64.or (i64.shl (local.get $rem) (i64.const 32))
                (i64.extend_i32_u (call $limb (local.get $x) (local.get $i)))))
      (call $set_limb (local.get $x) (local.get $i) (i32.wrap_i64 (i64.div_u (local.get $t) (local.get $m64))))
      (local.set $rem (i64.rem_u (local.get $t) (local.get $m64)))
      (local.set $i (i32.sub (local.get $i) (i32.const 1)))
      (br_if $l (i32.ge_s (local.get $i) (i32.const 0))))
    (i32.wrap_i64 (local.get $rem)))

  (func $is_zero (param $x i32) (result i32)
    (local $i i32)
    (loop $l
      (if (call $limb (local.get $x) (local.get $i)) (then (return (i32.const 0))))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $l (i32.lt_u (local.get $i) (i32.const 6))))
    (i32.const 1))

  (func $cmp (param $a i32) (param $b i32) (result i32)
    (local $i i32) (local $x i32) (local $y i32)
    (local.set $i (i32.const 5))
    (loop $l
      (local.set $x (call $limb (local.get $a) (local.get $i)))
      (local.set $y (call $limb (local.get $b) (local.get $i)))
      (if (i32.ne (local.get $x) (local.get $y))
        (then (return (select (i32.const -1) (i32.const 1) (i32.lt_u (local.get $x) (local.get $y))))))
      (local.set $i (i32.sub (local.get $i) (i32.const 1)))
      (br_if $l (i32.ge_s (local.get $i) (i32.const 0))))
    (i32.const 0))

  ;; dst = a + b (dst may be a or b)
  (func $add (param $dst i32) (param $a i32) (param $b i32)
    (local $i i32) (local $carry i64) (local $t i64)
    (loop $l
      (local.set $t
        (i64.add
          (i64.add (i64.extend_i32_u (call $limb (local.get $a) (local.get $i)))
                   (i64.extend_i32_u (call $limb (local.get $b) (local.get $i))))
          (local.get $carry)))
      (call $set_limb (local.get $dst) (local.get $i) (i32.wrap_i64 (local.get $t)))
      (local.set $carry (i64.shr_u (local.get $t) (i64.const 32)))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $l (i32.lt_u (local.get $i) (i32.const 6)))))

  ;; dst = a - b, a >= b
  (func $sub (param $dst i32) (param $a i32) (param $b i32)
    (local $i i32) (local $borrow i64) (local $t i64)
    (loop $l
      (local.set $t
        (i64.sub
          (i64.sub (i64.extend_i32_u (call $limb (local.get $a) (local.get $i)))
                   (i64.extend_i32_u (call $limb (local.get $b) (local.get $i))))
          (local.get $borrow)))
      (call $set_limb (local.get $dst) (local.get $i) (i32.wrap_i64 (local.get $t)))
      (local.set $borrow (i64.shr_u (local.get $t) (i64.const 63)))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $l (i32.lt_u (local.get $i) (i32.const 6)))))

  ;; dst = (a + b) mod n, for a, b < n
  (func $addmod (param $dst i32) (param $a i32) (param $b i32) (param $n i32)
    (call $add (i32.const 288) (local.get $a) (local.get $b))
    (if (i32.ge_s (call $cmp (i32.const 288) (local.get $n)) (i32.const 0))
      (then (call $sub (i32.const 288) (i32.const 288) (local.get $n))))
    (call $copy (local.get $dst) (i32.const 288)))

  ;; dst = (a * b) mod n by double-and-add
  (func $mulmod (param $dst i32) (param $a i32) (param $b i32) (param $n i32)
    (local $i i32)
    (call $zero (i32.const 256))
    (local.set $i (i32.const 191))
    (loop $l
      (call $addmod (i32.const 256) (i32.const 256) (i32.const 256) (local.get $n))
      (if (i32.and
            (i32.shr_u (call $limb (local.get $b) (i32.shr_u (local.get $i) (i32.const 5)))
                       (i32.and (local.get $i) (i32.const 31)))
            (i32.const 1))
        (then (call $addmod (i32.const 256) (i32.const 256) (local.get $a) (local.get $n))))
      (local.set $i (i32.sub (local.get $i) (i32.const 1)))
      (br_if $l (i32.ge_s (local.get $i) (i32.const 0))))
    (call $copy (local.get $dst) (i32.const 256)))

  ;; dst = base ^ exp mod n
  (func $powmod (param $dst i32) (param $base i32) (param $exp i32) (param $n i32)
    (call $copy (i32.const 320) (local.get $base))
    (call $copy (i32.const 352) (local.get $exp))
    (call $zero (i32.const 384))
    (call $set_limb (i32.const 384) (i32.const 0) (i32.const 1))
    (block $done
      (loop $l
        (br_if $done (call $is_zero (i32.const 352)))
        (if (i32.and (call $limb (i32.const 352) (i32.const 0)) (i32.const 1))
          (then (call $mulmod (i32.const 384) (i32.const 384) (i32.const 320) (local.get $n))))
        (call $mulmod (i32.const 320) (i32.const 320) (i32.const 320) (local.get $n))
        (drop (call $div_small (i32.const 352) (i32.const 2)))
        (br $l)))
    (call $copy (local.get $dst) (i32.const 384)))

  ;; dst = the decimal number in the zero-terminated string at p
  (func $parse_dec (param $dst i32) (param $p i32)
    (call $zero (local.get $dst))
    (block $done
      (loop $l
        (br_if $done (i32.eqz (i32.load8_u (local.get $p))))
        (call $mul_small_add (local.get $dst) (i32.const 10)
          (i32.sub (i32.load8_u (local.get $p)) (i32.const 48)))
        (local.set $p (i32.add (local.get $p) (i32.const 1)))
        (br $l))))

  ;; print x in decimal and a newline
  (func $put_dec (param $x i32) (local $pos i32)
    (call $copy (i32.const 416) (local.get $x))
    (local.set $pos (i32.const 3100))
    (loop $l
      (local.set $pos (i32.sub (local.get $pos) (i32.const 1)))
      (i32.store8 (local.get $pos) (i32.add (i32.const 48) (call $div_small (i32.const 416) (i32.const 10))))
      (br_if $l (i32.eqz (call $is_zero (i32.const 416)))))
    (call $put_bytes (local.get $pos) (i32.sub (i32.const 3100) (local.get $pos)))
    (call $putc (i32.const 10)))

  (func $main (export "_start") (local $i i32) (local $c i32) (local $pos i32)
    (call $parse_dec (i32.const 64) (i32.const 1400))
    (call $parse_dec (i32.const 96) (i32.const 1450))
    (call $parse_dec (i32.const 128) (i32.const 1460))

    ;; message
    (call $label (i32.const 1300) (i32.const 7))
    (call $put_bytes (i32.const 1100) (i32.const 13))
    (call $putc (i32.const 10))

    ;; hex data: b'...'
    (call $label (i32.const 1310) (i32.const 8))
    (call $putc (i32.const 98))
    (call $putc (i32.const 39))
    (call $zero (i32.const 160))
    (local.set $i (i32.const 0))
    (loop $h
      (local.set $c (i32.load8_u (i32.add (i32.const 1100) (local.get $i))))
      (call $putc (i32.load8_u (i32.add (i32.const 1200) (i32.shr_u (local.get $c) (i32.const 4)))))
      (call $putc (i32.load8_u (i32.add (i32.const 1200) (i32.and (local.get $c) (i32.const 15)))))
      (call $mul_small_add (i32.const 160) (i32.const 256) (local.get $c))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $h (i32.lt_u (local.get $i) (i32.const 13))))
    (call $putc (i32.const 39))
    (call $putc (i32.const 10))

    ;; plain text integer
    (call $label (i32.const 1320) (i32.const 18))
    (call $put_dec (i32.const 160))

    ;; encrypted text integer
    (call $powmod (i32.const 192) (i32.const 160) (i32.const 96) (i32.const 64))
    (call $label (i32.const 1344) (i32.const 22))
    (call $put_dec (i32.const 192))

    ;; decrypted text integer
    (call $powmod (i32.const 224) (i32.const 192) (i32.const 128) (i32.const 64))
    (call $label (i32.const 1370) (i32.const 22))
    (call $put_dec (i32.const 224))

    ;; decrypted text: the number back to bytes
    (call $label (i32.const 1300) (i32.const 7))
    (call $copy (i32.const 416) (i32.const 224))
    (local.set $pos (i32.const 3300))
    (loop $t
      (local.set $pos (i32.sub (local.get $pos) (i32.const 1)))
      (i32.store8 (local.get $pos) (call $div_small (i32.const 416) (i32.const 256)))
      (br_if $t (i32.eqz (call $is_zero (i32.const 416)))))
    (call $put_bytes (local.get $pos) (i32.sub (i32.const 3300) (local.get $pos)))
    (call $putc (i32.const 10))
    (call $flush))
)
