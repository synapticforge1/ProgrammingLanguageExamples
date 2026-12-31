;; Rosetta Code: Law of cosines - triples - https://rosettacode.org/wiki/Law_of_cosines_-_triples
;; Transliterated from main_py.py (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI for output. Run: wasmtime run main_wasm.wat  (or wat2wasm first)
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7     iovec for fd_write      8..11  bytes-written result
  ;;   16..63   scratch for int->text   1024.. the found triples, one i32 key each (lo*65536 + mid*256 + hi)
  ;;   2048..   text constants          4096..  output buffer (flushed once at the end)
  (global $out (mut i32) (i32.const 4096))
  (global $keys i32 (i32.const 1024))

  (data (i32.const 2048) "Integer triangular triples for sides 1..13:\0a")   ;; 44 bytes
  (data (i32.const 2112) " degrees has ")                                    ;; 13
  (data (i32.const 2128) " solutions:\0a    [")                              ;; 17
  (data (i32.const 2160) ", ")                                                ;; 2
  (data (i32.const 2170) "]\0a")                                              ;; 2
  (data (i32.const 2180) "Extra credit: ")                                    ;; 14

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
    (i32.store (i32.const 0) (i32.const 4096))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 4096)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 4096)))

  ;; ---- the algorithm ----
  ;; floor(sqrt(n)), corrected for rounding
  (func $isqrt (param $n i32) (result i32) (local $r i32)
    (local.set $r (i32.trunc_f64_s (f64.sqrt (f64.convert_i32_s (local.get $n)))))
    (block $d1
      (loop $l1
        (br_if $d1 (i32.le_s (i32.mul (local.get $r) (local.get $r)) (local.get $n)))
        (local.set $r (i32.sub (local.get $r) (i32.const 1)))
        (br $l1)))
    (block $d2
      (loop $l2
        (br_if $d2 (i32.gt_s
          (i32.mul (i32.add (local.get $r) (i32.const 1)) (i32.add (local.get $r) (i32.const 1)))
          (local.get $n)))
        (local.set $r (i32.add (local.get $r) (i32.const 1)))
        (br $l2)))
    (local.get $r))

  ;; stores the sorted triples of sides 1..n with a*a + b*b + coeff*a*b == c*c as keys; returns how many, keys sorted
  (func $triples (param $n i32) (param $coeff i32) (result i32)
    (local $a i32) (local $b i32) (local $c2 i32) (local $c i32) (local $x i32) (local $y i32) (local $z i32)
    (local $t i32) (local $count i32) (local $i i32) (local $j i32) (local $key i32)
    (local.set $a (i32.const 1))
    (block $adone
      (loop $aloop
        (br_if $adone (i32.gt_s (local.get $a) (local.get $n)))
        (local.set $b (i32.const 1))
        (block $bdone
          (loop $bloop
            (br_if $bdone (i32.gt_s (local.get $b) (local.get $a)))
            (local.set $c2 (i32.add
              (i32.add (i32.mul (local.get $a) (local.get $a)) (i32.mul (local.get $b) (local.get $b)))
              (i32.mul (local.get $coeff) (i32.mul (local.get $a) (local.get $b)))))
            (local.set $c (call $isqrt (local.get $c2)))
            (if (i32.and
                  (i32.le_s (local.get $c) (local.get $n))
                  (i32.eq (i32.mul (local.get $c) (local.get $c)) (local.get $c2)))
              (then
                (local.set $x (local.get $a)) (local.set $y (local.get $b)) (local.set $z (local.get $c))
                (if (i32.gt_s (local.get $x) (local.get $y))
                  (then (local.set $t (local.get $x)) (local.set $x (local.get $y)) (local.set $y (local.get $t))))
                (if (i32.gt_s (local.get $y) (local.get $z))
                  (then (local.set $t (local.get $y)) (local.set $y (local.get $z)) (local.set $z (local.get $t))))
                (if (i32.gt_s (local.get $x) (local.get $y))
                  (then (local.set $t (local.get $x)) (local.set $x (local.get $y)) (local.set $y (local.get $t))))
                (i32.store
                  (i32.add (global.get $keys) (i32.shl (local.get $count) (i32.const 2)))
                  (i32.add (i32.add (i32.shl (local.get $x) (i32.const 16)) (i32.shl (local.get $y) (i32.const 8)))
                           (local.get $z)))
                (local.set $count (i32.add (local.get $count) (i32.const 1)))))
            (local.set $b (i32.add (local.get $b) (i32.const 1)))
            (br $bloop)))
        (local.set $a (i32.add (local.get $a) (i32.const 1)))
        (br $aloop)))
    ;; insertion sort of the keys
    (local.set $i (i32.const 1))
    (block $sdone
      (loop $sloop
        (br_if $sdone (i32.ge_s (local.get $i) (local.get $count)))
        (local.set $key (i32.load (i32.add (global.get $keys) (i32.shl (local.get $i) (i32.const 2)))))
        (local.set $j (i32.sub (local.get $i) (i32.const 1)))
        (block $idone
          (loop $iloop
            (br_if $idone (i32.lt_s (local.get $j) (i32.const 0)))
            (br_if $idone (i32.le_s
              (i32.load (i32.add (global.get $keys) (i32.shl (local.get $j) (i32.const 2))))
              (local.get $key)))
            (i32.store
              (i32.add (global.get $keys) (i32.shl (i32.add (local.get $j) (i32.const 1)) (i32.const 2)))
              (i32.load (i32.add (global.get $keys) (i32.shl (local.get $j) (i32.const 2)))))
            (local.set $j (i32.sub (local.get $j) (i32.const 1)))
            (br $iloop)))
        (i32.store
          (i32.add (global.get $keys) (i32.shl (i32.add (local.get $j) (i32.const 1)) (i32.const 2)))
          (local.get $key))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $sloop)))
    (local.get $count))

  ;; the 60 degree triples for sides 1..n whose sides are not all equal, counted without keeping them
  (func $count_not_all_equal (param $n i32) (result i32)
    (local $a i32) (local $b i32) (local $c2 i32) (local $c i32) (local $count i32)
    (local.set $a (i32.const 1))
    (block $adone
      (loop $aloop
        (br_if $adone (i32.gt_s (local.get $a) (local.get $n)))
        (local.set $b (i32.const 1))
        (block $bdone
          (loop $bloop
            (br_if $bdone (i32.gt_s (local.get $b) (local.get $a)))
            (local.set $c2 (i32.sub
              (i32.add (i32.mul (local.get $a) (local.get $a)) (i32.mul (local.get $b) (local.get $b)))
              (i32.mul (local.get $a) (local.get $b))))
            (local.set $c (call $isqrt (local.get $c2)))
            (if (i32.and
                  (i32.and
                    (i32.le_s (local.get $c) (local.get $n))
                    (i32.eq (i32.mul (local.get $c) (local.get $c)) (local.get $c2)))
                  (i32.ne (local.get $a) (local.get $b)))   ;; a == b gives c == a: all equal
              (then (local.set $count (i32.add (local.get $count) (i32.const 1)))))
            (local.set $b (i32.add (local.get $b) (i32.const 1)))
            (br $bloop)))
        (local.set $a (i32.add (local.get $a) (i32.const 1)))
        (br $aloop)))
    (local.get $count))

  ;; prints one angle's line pair
  (func $show (param $angle i32) (param $coeff i32) (local $count i32) (local $i i32) (local $key i32)
    (local.set $count (call $triples (i32.const 13) (local.get $coeff)))
    (call $putc (i32.const 32)) (call $putc (i32.const 32))
    (if (i32.lt_s (local.get $angle) (i32.const 100)) (then (call $putc (i32.const 32))))
    (call $put_int (local.get $angle))
    (call $put_str (i32.const 2112) (i32.const 13))
    (call $put_int (local.get $count))
    (call $put_str (i32.const 2128) (i32.const 17))
    (block $done
      (loop $next
        (br_if $done (i32.ge_s (local.get $i) (local.get $count)))
        (if (i32.gt_s (local.get $i) (i32.const 0))
          (then (call $put_str (i32.const 2160) (i32.const 2))))
        (local.set $key (i32.load (i32.add (global.get $keys) (i32.shl (local.get $i) (i32.const 2)))))
        (call $putc (i32.const 40)) ;; '('
        (call $put_int (i32.shr_u (local.get $key) (i32.const 16)))
        (call $put_str (i32.const 2160) (i32.const 2))
        (call $put_int (i32.and (i32.shr_u (local.get $key) (i32.const 8)) (i32.const 255)))
        (call $put_str (i32.const 2160) (i32.const 2))
        (call $put_int (i32.and (local.get $key) (i32.const 255)))
        (call $putc (i32.const 41)) ;; ')'
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next)))
    (call $put_str (i32.const 2170) (i32.const 2)))

  (func (export "_start")
    (call $put_str (i32.const 2048) (i32.const 44))
    (call $show (i32.const 90) (i32.const 0))
    (call $show (i32.const 60) (i32.const -1))
    (call $show (i32.const 120) (i32.const 1))
    (call $put_str (i32.const 2180) (i32.const 14))
    (call $put_int (call $count_not_all_equal (i32.const 10000)))
    (call $putc (i32.const 10))
    (call $flush)))
