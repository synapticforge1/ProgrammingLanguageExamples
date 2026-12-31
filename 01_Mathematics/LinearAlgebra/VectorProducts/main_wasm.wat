;; Rosetta Code: Vector products - https://rosettacode.org/wiki/Vector_products
;; Transliterated from main_py.py (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; 0..7 iovec, 8..11 bytes written, 16..63 scratch for int->text, 4096.. output buffer
  ;; 1024 a, 1040 b, 1056 c, 1072 b x c, 1088 a x b, 1104 a x (b x c): three i32 each
  (global $out (mut i32) (i32.const 4096))

  ;; a = (3, 4, 5)  b = (4, 3, 5)  c = (-5, -12, -13)
  (data (i32.const 1024) "\03\00\00\00" "\04\00\00\00" "\05\00\00\00")
  (data (i32.const 1040) "\04\00\00\00" "\03\00\00\00" "\05\00\00\00")
  (data (i32.const 1056) "\fb\ff\ff\ff" "\f4\ff\ff\ff" "\f3\ff\ff\ff")
  (data (i32.const 2048) "a = ")
  (data (i32.const 2056) ";  b = ")
  (data (i32.const 2064) ";  c = ")
  (data (i32.const 2072) "a . b = ")
  (data (i32.const 2080) "a x b = ")
  (data (i32.const 2096) "a . (b x c) = ")
  (data (i32.const 2112) "a x (b x c) = ")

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
    (if (i32.lt_s (local.get $v) (i32.const 0))
      (then
        (call $putc (i32.const 45))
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

  (func $flush
    (i32.store (i32.const 0) (i32.const 4096))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 4096)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 4096)))

  ;; element $i of the vector at $p
  (func $el (param $p i32) (param $i i32) (result i32)
    (i32.load (i32.add (local.get $p) (i32.shl (local.get $i) (i32.const 2)))))

  ;; out = a x b for the 3-vectors at $a, $b, $o
  (func $crossp (param $a i32) (param $b i32) (param $o i32)
    (i32.store (local.get $o)
      (i32.sub (i32.mul (call $el (local.get $a) (i32.const 1)) (call $el (local.get $b) (i32.const 2)))
               (i32.mul (call $el (local.get $a) (i32.const 2)) (call $el (local.get $b) (i32.const 1)))))
    (i32.store (i32.add (local.get $o) (i32.const 4))
      (i32.sub (i32.mul (call $el (local.get $a) (i32.const 2)) (call $el (local.get $b) (i32.const 0)))
               (i32.mul (call $el (local.get $a) (i32.const 0)) (call $el (local.get $b) (i32.const 2)))))
    (i32.store (i32.add (local.get $o) (i32.const 8))
      (i32.sub (i32.mul (call $el (local.get $a) (i32.const 0)) (call $el (local.get $b) (i32.const 1)))
               (i32.mul (call $el (local.get $a) (i32.const 1)) (call $el (local.get $b) (i32.const 0))))))

  (func $dotp (param $a i32) (param $b i32) (result i32) (local $i i32) (local $sum i32)
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $i) (i32.const 3)))
        (local.set $sum
          (i32.add (local.get $sum)
            (i32.mul (call $el (local.get $a) (local.get $i)) (call $el (local.get $b) (local.get $i)))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next)))
    (local.get $sum))

  ;; "(x, y, z)"
  (func $put_vec (param $p i32)
    (call $putc (i32.const 40))
    (call $put_int (call $el (local.get $p) (i32.const 0)))
    (call $putc (i32.const 44)) (call $putc (i32.const 32))
    (call $put_int (call $el (local.get $p) (i32.const 1)))
    (call $putc (i32.const 44)) (call $putc (i32.const 32))
    (call $put_int (call $el (local.get $p) (i32.const 2)))
    (call $putc (i32.const 41)))

  (func (export "_start")
    ;; a = ...;  b = ...;  c = ...
    (call $put_str (i32.const 2048) (i32.const 4))
    (call $put_vec (i32.const 1024))
    (call $put_str (i32.const 2056) (i32.const 7))
    (call $put_vec (i32.const 1040))
    (call $put_str (i32.const 2064) (i32.const 7))
    (call $put_vec (i32.const 1056))
    (call $putc (i32.const 10))
    ;; a . b
    (call $put_str (i32.const 2072) (i32.const 8))
    (call $put_int (call $dotp (i32.const 1024) (i32.const 1040)))
    (call $putc (i32.const 10))
    ;; a x b
    (call $crossp (i32.const 1024) (i32.const 1040) (i32.const 1088))
    (call $put_str (i32.const 2080) (i32.const 8))
    (call $put_vec (i32.const 1088))
    (call $putc (i32.const 10))
    ;; a . (b x c), a x (b x c)
    (call $crossp (i32.const 1040) (i32.const 1056) (i32.const 1072))
    (call $put_str (i32.const 2096) (i32.const 14))
    (call $put_int (call $dotp (i32.const 1024) (i32.const 1072)))
    (call $putc (i32.const 10))
    (call $crossp (i32.const 1024) (i32.const 1072) (i32.const 1104))
    (call $put_str (i32.const 2112) (i32.const 14))
    (call $put_vec (i32.const 1104))
    (call $putc (i32.const 10))
    (call $flush)))
