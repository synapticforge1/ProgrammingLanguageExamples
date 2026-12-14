;; Rosetta Code: Variable-length quantity - https://rosettacode.org/wiki/Variable-length_quantity
;; Transliterated from main_c.c (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; Hand-written; 32-bit arithmetic is enough for the test numbers (at most 22 bits). Output through WASI fd_write.
(module
  (import "wasi_snapshot_preview1" "fd_write" (func $fd_write (param i32 i32 i32 i32) (result i32)))
  (memory (export "memory") 1)
  ;; memory map: 8 iovec, 32 octet sequence, 64 digit scratch, 2048 output buffer
  ;; test numbers as i32: 254 255 256 257 65534 65535 65536 65537 0x200000 0x1fffff
  (data (i32.const 512) "\fe\00\00\00\ff\00\00\00\00\01\00\00\01\01\00\00\fe\ff\00\00\ff\ff\00\00\00\00\01\00\01\00\01\00\00\00\20\00\ff\ff\1f\00")
  (data (i32.const 600) "int: ")
  (data (i32.const 610) " bin: ")
  (data (i32.const 620) " vlq: ")
  (data (i32.const 630) " vlq->int: ")
  (global $len (mut i32) (i32.const 0))

  (func $putc (param $c i32)
    (i32.store8 (i32.add (i32.const 2048) (global.get $len)) (local.get $c))
    (global.set $len (i32.add (global.get $len) (i32.const 1))))

  (func $flush
    (i32.store (i32.const 8) (i32.const 2048))
    (i32.store (i32.const 12) (global.get $len))
    (drop (call $fd_write (i32.const 1) (i32.const 8) (i32.const 1) (i32.const 24)))
    (global.set $len (i32.const 0)))

  (func $put_str (param $p i32) (param $n i32)
    (local $i i32)
    (loop $l
      (if (i32.lt_u (local.get $i) (local.get $n))
        (then
          (call $putc (i32.load8_u (i32.add (local.get $p) (local.get $i))))
          (local.set $i (i32.add (local.get $i) (i32.const 1)))
          (br $l)))))

  (func $spaces (param $n i32)
    (loop $l
      (if (i32.gt_s (local.get $n) (i32.const 0))
        (then
          (call $putc (i32.const 32))
          (local.set $n (i32.sub (local.get $n) (i32.const 1)))
          (br $l)))))

  ;; eight bits of an octet
  (func $put_bits8 (param $b i32)
    (local $k i32)
    (local.set $k (i32.const 7))
    (loop $l
      (call $putc (i32.add (i32.const 48)
        (i32.and (i32.shr_u (local.get $b) (local.get $k)) (i32.const 1))))
      (if (i32.gt_s (local.get $k) (i32.const 0))
        (then
          (local.set $k (i32.sub (local.get $k) (i32.const 1)))
          (br $l)))))

  ;; decimal, right-aligned in $w columns
  (func $put_dec_pad (param $x i32) (param $w i32)
    (local $d i32) (local $p i32) (local $t i32)
    (local.set $p (i32.const 96))
    (local.set $t (local.get $x))
    (loop $l
      (local.set $p (i32.sub (local.get $p) (i32.const 1)))
      (i32.store8 (local.get $p) (i32.add (i32.const 48) (i32.rem_u (local.get $t) (i32.const 10))))
      (local.set $d (i32.add (local.get $d) (i32.const 1)))
      (local.set $t (i32.div_u (local.get $t) (i32.const 10)))
      (br_if $l (local.get $t)))
    (call $spaces (i32.sub (local.get $w) (local.get $d)))
    (call $put_str (local.get $p) (local.get $d)))

  ;; to_seq: octets at 32, returns their count
  (func $to_seq (param $x i32) (result i32)
    (local $i i32) (local $j i32)
    (local.set $i (i32.const 4))
    (block $done
      (loop $l
        (br_if $done (i32.eqz (local.get $i)))
        (br_if $done (i32.and (local.get $x)
          (i32.shl (i32.const 127) (i32.mul (local.get $i) (i32.const 7)))))
        (local.set $i (i32.sub (local.get $i) (i32.const 1)))
        (br $l)))
    (loop $m
      (i32.store8 (i32.add (i32.const 32) (local.get $j))
        (i32.or
          (i32.and
            (i32.shr_u (local.get $x)
              (i32.mul (i32.sub (local.get $i) (local.get $j)) (i32.const 7)))
            (i32.const 127))
          (i32.const 128)))
      (local.set $j (i32.add (local.get $j) (i32.const 1)))
      (br_if $m (i32.le_s (local.get $j) (local.get $i))))
    (i32.store8 (i32.add (i32.const 32) (local.get $i))
      (i32.xor (i32.load8_u (i32.add (i32.const 32) (local.get $i))) (i32.const 128)))
    (i32.add (local.get $i) (i32.const 1)))

  (func $from_seq (param $n i32) (result i32)
    (local $r i32) (local $k i32)
    (loop $l
      (if (i32.lt_s (local.get $k) (local.get $n))
        (then
          (local.set $r (i32.or (i32.shl (local.get $r) (i32.const 7))
            (i32.and (i32.load8_u (i32.add (i32.const 32) (local.get $k))) (i32.const 127))))
          (local.set $k (i32.add (local.get $k) (i32.const 1)))
          (br $l))))
    (local.get $r))

  (func (export "_start")
    (local $idx i32) (local $x i32) (local $n i32) (local $nb i32) (local $i i32)
    (loop $outer
      (local.set $x (i32.load (i32.add (i32.const 512) (i32.mul (local.get $idx) (i32.const 4)))))
      (local.set $n (call $to_seq (local.get $x)))
      (local.set $nb (i32.const 1))
      (block $d
        (loop $l
          (br_if $d (i32.ge_s (local.get $nb) (i32.const 4)))
          (br_if $d (i32.eqz (i32.shr_u (local.get $x) (i32.mul (i32.const 8) (local.get $nb)))))
          (local.set $nb (i32.add (local.get $nb) (i32.const 1)))
          (br $l)))
      (call $put_str (i32.const 600) (i32.const 5))
      (call $put_dec_pad (local.get $x) (i32.const 7))
      (call $put_str (i32.const 610) (i32.const 6))
      (call $spaces (i32.sub (i32.const 26) (i32.sub (i32.mul (local.get $nb) (i32.const 9)) (i32.const 1))))
      (local.set $i (i32.sub (local.get $nb) (i32.const 1)))
      (loop $b
        (if (i32.ne (local.get $i) (i32.sub (local.get $nb) (i32.const 1)))
          (then (call $putc (i32.const 95))))
        (call $put_bits8 (i32.and (i32.shr_u (local.get $x) (i32.mul (i32.const 8) (local.get $i))) (i32.const 255)))
        (local.set $i (i32.sub (local.get $i) (i32.const 1)))
        (br_if $b (i32.ge_s (local.get $i) (i32.const 0))))
      (call $put_str (i32.const 620) (i32.const 6))
      (call $spaces (i32.sub (i32.const 35) (i32.sub (i32.mul (local.get $n) (i32.const 9)) (i32.const 1))))
      ;; most significant group first, continuation flag set on all but the first octet
      (local.set $i (i32.const 0))
      (loop $v
        (if (i32.gt_s (local.get $i) (i32.const 0))
          (then (call $putc (i32.const 95))))
        (call $put_bits8
          (i32.or
            (i32.and (i32.load8_u (i32.add (i32.const 32) (local.get $i))) (i32.const 127))
            (select (i32.const 128) (i32.const 0) (i32.gt_s (local.get $i) (i32.const 0)))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br_if $v (i32.lt_s (local.get $i) (local.get $n))))
      (call $put_str (i32.const 630) (i32.const 11))
      (call $put_dec_pad (call $from_seq (local.get $n)) (i32.const 7))
      (call $putc (i32.const 10))
      (local.set $idx (i32.add (local.get $idx) (i32.const 1)))
      (br_if $outer (i32.lt_s (local.get $idx) (i32.const 10))))
    (call $flush))
)
