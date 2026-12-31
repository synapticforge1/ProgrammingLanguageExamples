;; Rosetta Code: Tonelli-Shanks algorithm - https://rosettacode.org/wiki/Tonelli-Shanks_algorithm
;; Transliterated from main_c.c (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; Hand-written big-number arithmetic: a 192-bit unsigned number is 6 x 32-bit limbs (little-endian) in memory, with
;; add, subtract, compare, multiply and divide by a small number, and modular multiplication by double-and-add
;; (p is 167 bits, so every sum stays below 2^168). Output goes through WASI fd_write.
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout (each big number takes 32 bytes, 24 used):
  ;;   0..7 iovec, 8..11 bytes written
  ;;   256 R (mulmod), 288 T (addmod), 320 B, 352 EX, 384 RES (modpow), 416 TMP (printing)
  ;;   512 onward: the variables of $ts, named by the globals below
  ;;   1024.. the test data, 3000..3100 digit buffer, 4096.. output buffer (flushed once at the end)
  (global $out (mut i32) (i32.const 4096))
  (global $n i32 (i32.const 512))
  (global $p i32 (i32.const 544))
  (global $one i32 (i32.const 576))
  (global $pm1 i32 (i32.const 608))
  (global $half i32 (i32.const 640))
  (global $q i32 (i32.const 672))
  (global $z i32 (i32.const 704))
  (global $c i32 (i32.const 736))
  (global $r i32 (i32.const 768))
  (global $t i32 (i32.const 800))
  (global $zz i32 (i32.const 832))
  (global $b i32 (i32.const 864))
  (global $e i32 (i32.const 896))
  (global $lz i32 (i32.const 928))
  (global $root2 i32 (i32.const 960))

  ;; n and p of each test, zero-terminated decimals; an empty string ends the list
  (data (i32.const 1024)
    "10\00" "13\00"
    "56\00" "101\00"
    "1030\00" "10009\00"
    "44402\00" "100049\00"
    "665820697\00" "1000000009\00"
    "881398088036\00" "1000000000039\00"
    "41660815127637347468140745042827704103445750172002\00"
    "100000000000000000000000000000000000000000000000577\00"
    "\00")
  (data (i32.const 1400) "n = \00")
  (data (i32.const 1410) " p = \00")
  (data (i32.const 1420) "\09  roots : \00")
  (data (i32.const 1440) "\09  no solution exists\00")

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

  ;; x = v, for a small v
  (func $big_from (param $x i32) (param $v i32)
    (call $zero (local.get $x))
    (call $set_limb (local.get $x) (i32.const 0) (local.get $v)))

  (func $is_odd (param $x i32) (result i32)
    (i32.and (call $limb (local.get $x) (i32.const 0)) (i32.const 1)))

  ;; dst = a ^ b mod n
  (func $modpow (param $dst i32) (param $a i32) (param $b i32) (param $n i32)
    (call $copy (i32.const 320) (local.get $a))
    (call $copy (i32.const 352) (local.get $b))
    (call $big_from (i32.const 384) (i32.const 1))
    (block $done
      (loop $l
        (br_if $done (call $is_zero (i32.const 352)))
        (if (call $is_odd (i32.const 352))
          (then (call $mulmod (i32.const 384) (i32.const 384) (i32.const 320) (local.get $n))))
        (call $mulmod (i32.const 320) (i32.const 320) (i32.const 320) (local.get $n))
        (drop (call $div_small (i32.const 352) (i32.const 2)))
        (br $l)))
    (call $copy (local.get $dst) (i32.const 384)))

  ;; Tonelli-Shanks on $n and $p: returns 1 with the roots in $r and $root2, or 0 when n is not a square mod p
  (func $ts (result i32)
    (local $ss i32) (local $m i32) (local $i i32) (local $k i32)
    (call $big_from (global.get $one) (i32.const 1))
    (call $sub (global.get $pm1) (global.get $p) (global.get $one))
    (call $copy (global.get $half) (global.get $pm1)) ;; (p - 1) / 2
    (drop (call $div_small (global.get $half) (i32.const 2)))

    (call $modpow (global.get $lz) (global.get $n) (global.get $half) (global.get $p))
    (if (call $cmp (global.get $lz) (global.get $one))
      (then (return (i32.const 0))))

    ;; p - 1 = q * 2^ss with q odd
    (call $copy (global.get $q) (global.get $pm1))
    (block $odd
      (loop $l
        (br_if $odd (call $is_odd (global.get $q)))
        (local.set $ss (i32.add (local.get $ss) (i32.const 1)))
        (drop (call $div_small (global.get $q) (i32.const 2)))
        (br $l)))

    (if (i32.eq (local.get $ss) (i32.const 1))
      (then
        (call $add (global.get $e) (global.get $p) (global.get $one)) ;; (p + 1) / 4
        (drop (call $div_small (global.get $e) (i32.const 4)))
        (call $modpow (global.get $r) (global.get $n) (global.get $e) (global.get $p))
        (call $sub (global.get $root2) (global.get $p) (global.get $r))
        (return (i32.const 1))))

    ;; the first non-square z
    (call $big_from (global.get $z) (i32.const 2))
    (block $found
      (loop $l
        (call $modpow (global.get $lz) (global.get $z) (global.get $half) (global.get $p))
        (br_if $found (i32.eqz (call $cmp (global.get $lz) (global.get $pm1))))
        (call $add (global.get $z) (global.get $z) (global.get $one))
        (br $l)))

    (call $modpow (global.get $c) (global.get $z) (global.get $q) (global.get $p))
    (call $add (global.get $e) (global.get $q) (global.get $one)) ;; (q + 1) / 2
    (drop (call $div_small (global.get $e) (i32.const 2)))
    (call $modpow (global.get $r) (global.get $n) (global.get $e) (global.get $p))
    (call $modpow (global.get $t) (global.get $n) (global.get $q) (global.get $p))
    (local.set $m (local.get $ss))

    (block $done
      (loop $main
        (br_if $done (i32.eqz (call $cmp (global.get $t) (global.get $one))))
        ;; the lowest i with t^(2^i) = 1
        (local.set $i (i32.const 0))
        (call $copy (global.get $zz) (global.get $t))
        (block $stop
          (loop $l
            (br_if $stop (i32.eqz (call $cmp (global.get $zz) (global.get $one))))
            (br_if $stop (i32.ge_u (local.get $i) (i32.sub (local.get $m) (i32.const 1))))
            (call $mulmod (global.get $zz) (global.get $zz) (global.get $zz) (global.get $p))
            (local.set $i (i32.add (local.get $i) (i32.const 1)))
            (br $l)))
        ;; b = c^(2^(m - i - 1))
        (call $copy (global.get $b) (global.get $c))
        (local.set $k (i32.sub (i32.sub (local.get $m) (local.get $i)) (i32.const 1)))
        (block $stop
          (loop $l
            (br_if $stop (i32.eqz (local.get $k)))
            (call $mulmod (global.get $b) (global.get $b) (global.get $b) (global.get $p))
            (local.set $k (i32.sub (local.get $k) (i32.const 1)))
            (br $l)))
        (call $mulmod (global.get $r) (global.get $r) (global.get $b) (global.get $p))
        (call $mulmod (global.get $c) (global.get $b) (global.get $b) (global.get $p))
        (call $mulmod (global.get $t) (global.get $t) (global.get $c) (global.get $p))
        (local.set $m (local.get $i))
        (br $main)))
    (call $sub (global.get $root2) (global.get $p) (global.get $r))
    (i32.const 1))

  (func $strlen (param $s i32) (result i32) (local $i i32)
    (block $done
      (loop $l
        (br_if $done (i32.eqz (i32.load8_u (i32.add (local.get $s) (local.get $i)))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $l)))
    (local.get $i))

  (func $put_str (param $s i32)
    (call $put_bytes (local.get $s) (call $strlen (local.get $s))))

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

  ;; print x in decimal
  (func $put_dec (param $x i32) (local $pos i32)
    (call $copy (i32.const 416) (local.get $x))
    (local.set $pos (i32.const 3100))
    (loop $l
      (local.set $pos (i32.sub (local.get $pos) (i32.const 1)))
      (i32.store8 (local.get $pos) (i32.add (i32.const 48) (call $div_small (i32.const 416) (i32.const 10))))
      (br_if $l (i32.eqz (call $is_zero (i32.const 416)))))
    (call $put_bytes (local.get $pos) (i32.sub (i32.const 3100) (local.get $pos))))

  (func $test (param $ns i32) (param $ps i32)
    (call $parse_dec (global.get $n) (local.get $ns))
    (call $parse_dec (global.get $p) (local.get $ps))
    (call $put_str (i32.const 1400)) ;; "n = "
    (call $put_str (local.get $ns))
    (call $put_str (i32.const 1410)) ;; " p = "
    (call $put_str (local.get $ps))
    (call $putc (i32.const 10))
    (if (call $ts)
      (then
        (call $put_str (i32.const 1420)) ;; "\t  roots : "
        (call $put_dec (global.get $r))
        (call $putc (i32.const 32))
        (call $put_dec (global.get $root2)))
      (else (call $put_str (i32.const 1440)))) ;; "\t  no solution exists"
    (call $putc (i32.const 10)))

  (func (export "_start") (local $ns i32) (local $ps i32)
    (local.set $ns (i32.const 1024))
    (block $done
      (loop $next
        (br_if $done (i32.eqz (i32.load8_u (local.get $ns))))
        (local.set $ps (i32.add (i32.add (local.get $ns) (call $strlen (local.get $ns))) (i32.const 1)))
        (call $test (local.get $ns) (local.get $ps))
        (local.set $ns (i32.add (i32.add (local.get $ps) (call $strlen (local.get $ps))) (i32.const 1)))
        (br $next)))
    (call $flush)))
