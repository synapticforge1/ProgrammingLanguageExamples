;; Rosetta Code: Pointers and references - https://rosettacode.org/wiki/Pointers_and_references
;; Transliterated from main_c.c (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI for output. Pointers here are i32 offsets into linear memory and
;; function pointers are indexes into a funcref table (call_indirect); null is 0.
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (type $printer (func (param i32)))
  (memory (export "memory") 1)
  (table 1 funcref)
  (elem (i32.const 0) $foo)
  ;; Memory layout:
  ;;   0..7 iovec  8..11 written  16..63 digit scratch
  ;;   100 var (3)  104 other (7)  108 d.value (10)  112 x.value (0)
  ;;   128 arr (1 2 3)  144 copy  1024 array (1 2 3 7)  2048.. NUL-terminated strings  4096.. output buffer
  (global $out (mut i32) (i32.const 4096))

  (data (i32.const 100) "\03\00\00\00" "\07\00\00\00")
  (data (i32.const 128) "\01\00\00\00" "\02\00\00\00" "\03\00\00\00")
  (data (i32.const 1024) "\01\00\00\00" "\02\00\00\00" "\03\00\00\00" "\07\00\00\00")
  (data (i32.const 2048) "foo\00")
  (data (i32.const 2112) "var = \00")
  (data (i32.const 2176) ", *pointer = \00")
  (data (i32.const 2240) "after *pointer = 42: var = \00")
  (data (i32.const 2304) "pointer rebound to other: *pointer = \00")
  (data (i32.const 2368) "element 4 through an array pointer: \00")
  (data (i32.const 2432) "alias of an object sees the change: \00")
  (data (i32.const 2496) "arr = \00")
  (data (i32.const 2560) ", alias = \00")
  (data (i32.const 2624) ", copy = \00")
  (data (i32.const 2688) "pointer is null: \00")
  (data (i32.const 2752) "true\00")
  (data (i32.const 2816) "false\00")

  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  (func $put_str (param $p i32)
    (block $done
      (loop $next
        (br_if $done (i32.eqz (i32.load8_u (local.get $p))))
        (call $putc (i32.load8_u (local.get $p)))
        (local.set $p (i32.add (local.get $p) (i32.const 1)))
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

  (func $nl (call $putc (i32.const 10)))

  (func $flush
    (i32.store (i32.const 0) (i32.const 4096))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 4096)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 4096)))

  (func $foo (type $printer) (param $s i32)
    (call $put_str (local.get $s))
    (call $nl))

  ;; three ints starting at a pointer, separated by spaces
  (func $put3 (param $p i32)
    (call $put_int (i32.load (local.get $p)))
    (call $putc (i32.const 32))
    (call $put_int (i32.load offset=4 (local.get $p)))
    (call $putc (i32.const 32))
    (call $put_int (i32.load offset=8 (local.get $p))))

  (func (export "_start") (local $p i32) (local $alias i32) (local $same i32)
    ;; d = new object with value 10
    (i32.store (i32.const 108) (i32.const 10))
    (call $put_int (i32.load (i32.const 108)))
    (call $nl)

    ;; a function pointer in a table
    (call_indirect (type $printer) (i32.const 2048) (i32.const 0))

    ;; int *pointer = &var
    (local.set $p (i32.const 100))
    (call $put_str (i32.const 2112))
    (call $put_int (i32.load (i32.const 100)))
    (call $put_str (i32.const 2176))
    (call $put_int (i32.load (local.get $p)))
    (call $nl)
    (i32.store (local.get $p) (i32.const 42))
    (call $put_str (i32.const 2240))
    (call $put_int (i32.load (i32.const 100)))
    (call $nl)
    (local.set $p (i32.const 104))
    (call $put_str (i32.const 2304))
    (call $put_int (i32.load (local.get $p)))
    (call $nl)

    ;; pointer into an array, offset of three ints
    (local.set $p (i32.const 1024))
    (call $put_str (i32.const 2368))
    (call $put_int (i32.load (i32.add (local.get $p) (i32.const 12))))
    (call $nl)

    ;; alias of an object
    (local.set $alias (i32.const 112))
    (i32.store (i32.const 112) (i32.const 5))
    (call $put_str (i32.const 2432))
    (call $put_int (i32.load (local.get $alias)))
    (call $nl)

    ;; alias and copy of an array
    (local.set $same (i32.const 128))
    (i32.store (i32.const 128) (i32.const 99))
    (memory.copy (i32.const 144) (i32.const 128) (i32.const 12))
    (i32.store (i32.const 132) (i32.const 77))
    (call $put_str (i32.const 2496))
    (call $put3 (i32.const 128))
    (call $put_str (i32.const 2560))
    (call $put3 (local.get $same))
    (call $put_str (i32.const 2624))
    (call $put3 (i32.const 144))
    (call $nl)

    ;; pointer = NULL
    (local.set $p (i32.const 0))
    (call $put_str (i32.const 2688))
    (if (i32.eqz (local.get $p))
      (then (call $put_str (i32.const 2752)))
      (else (call $put_str (i32.const 2816))))
    (call $nl)
    (call $flush)))
