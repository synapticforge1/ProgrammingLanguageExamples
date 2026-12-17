;; Rosetta Code: Reflection/List properties - https://rosettacode.org/wiki/Reflection/List_properties
;; Transliterated from main_c.c (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly has no reflection, classes or properties (D73). The module keeps a property table in linear memory
;; (name pointer and length, kind, then a string pointer and length or an int) and walks it, which is what the
;; listing of a real object's properties would do. The table is in name order.
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7     iovec for fd_write      8..11  bytes-written result
  ;;   16..63   scratch for int->text   1024.. the property table (7 records of 5 i32)
  ;;   2048..   the name and value strings   4096.. output buffer (flushed once at the end)
  (global $out (mut i32) (i32.const 4096))
  (global $table i32 (i32.const 1024))
  (global $count i32 (i32.const 7))

  (data (i32.const 2048) "base_prop")
  (data (i32.const 2057) "inherited public value")
  (data (i32.const 2079) "private_prop")
  (data (i32.const 2091) "private value")
  (data (i32.const 2104) "prop1")
  (data (i32.const 2109) "abc")
  (data (i32.const 2112) "prop2")
  (data (i32.const 2117) "prop3")
  (data (i32.const 2122) "property without backing field")
  (data (i32.const 2152) "prop4")
  (data (i32.const 2157) "delegated value")
  (data (i32.const 2172) "protected_prop")
  (data (i32.const 2186) "inherited protected value")
  (data (i32.const 1024) "\00\08\00\00\09\00\00\00\00\00\00\00\09\08\00\00\16\00\00\00\1f\08\00\00\0c\00\00\00\00\00\00\00\2b\08\00\00\0d\00\00\00\38\08\00\00\05\00\00\00\00\00\00\00\3d\08\00\00\03\00\00\00\40\08\00\00\05\00\00\00\01\00\00\00\01\00\00\00\00\00\00\00\45\08\00\00\05\00\00\00\00\00\00\00\4a\08\00\00\1e\00\00\00\68\08\00\00\05\00\00\00\00\00\00\00\6d\08\00\00\0f\00\00\00\7c\08\00\00\0e\00\00\00\00\00\00\00\8a\08\00\00\19\00\00\00")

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

  ;; one table record: field $k of record $i
  (func $field (param $i i32) (param $k i32) (result i32)
    (i32.load (i32.add (global.get $table)
      (i32.add (i32.mul (local.get $i) (i32.const 20)) (i32.shl (local.get $k) (i32.const 2))))))

  (func $list_properties (local $i i32) (local $n i32)
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $i) (global.get $count)))
        (local.set $n (call $field (local.get $i) (i32.const 1)))
        (call $put_str (call $field (local.get $i) (i32.const 0)) (local.get $n))
        (loop $pad ;; pad the name to 13 columns
          (if (i32.lt_u (local.get $n) (i32.const 13))
            (then
              (call $putc (i32.const 32))
              (local.set $n (i32.add (local.get $n) (i32.const 1)))
              (br $pad))))
        (call $putc (i32.const 32)) (call $putc (i32.const 45)) (call $putc (i32.const 62)) (call $putc (i32.const 32)) ;; " -> "
        (if (i32.eqz (call $field (local.get $i) (i32.const 2)))
          (then (call $put_str (call $field (local.get $i) (i32.const 3)) (call $field (local.get $i) (i32.const 4))))
          (else (call $put_int (call $field (local.get $i) (i32.const 3)))))
        (call $putc (i32.const 10))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next))))

  (func (export "_start")
    (call $list_properties)
    (call $flush))
)
