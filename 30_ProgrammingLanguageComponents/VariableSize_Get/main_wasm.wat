;; Rosetta Code: Variable size/Get - https://rosettacode.org/wiki/Variable_size/Get
;; Transliterated from main_c.c (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly has no sizeof. The closest honest means is to measure: store an all-ones value of each type into
;; cleared memory and count the bytes it set. WASI preview 1 output. Run: wasmtime run main_wasm.wat
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; 0..7 iovec, 8..11 bytes written, 16..63 int scratch, 1024.. names, 2048..2055 measuring window, 4096.. output
  (global $out (mut i32) (i32.const 4096))

  ;; name table: ptr (1024 + 16*k) holds the name, NUL padded to 16 bytes
  (data (i32.const 1024) "i8 (store8)\00\00\00\00\00")
  (data (i32.const 1040) "i16 (store16)\00\00\00")
  (data (i32.const 1056) "i32\00\00\00\00\00\00\00\00\00\00\00\00\00")
  (data (i32.const 1072) "i64\00\00\00\00\00\00\00\00\00\00\00\00\00")
  (data (i32.const 1088) "f32\00\00\00\00\00\00\00\00\00\00\00\00\00")
  (data (i32.const 1104) "f64\00\00\00\00\00\00\00\00\00\00\00\00\00")
  (data (i32.const 1120) " contains \00")
  (data (i32.const 1136) " bytes.\0a\00")

  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  ;; print the NUL-terminated string at $p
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

  (func $flush
    (i32.store (i32.const 0) (i32.const 4096))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 4096)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 4096)))

  ;; store an all-ones value of type $k (0 i8, 1 i16, 2 i32, 3 i64, 4 f32, 5 f64) into a cleared window and
  ;; return how many bytes became 0xff
  (func $measure (param $k i32) (result i32) (local $i i32) (local $n i32)
    (i64.store (i32.const 2048) (i64.const 0))
    (if (i32.eq (local.get $k) (i32.const 0))
      (then (i32.store8 (i32.const 2048) (i32.const -1))))
    (if (i32.eq (local.get $k) (i32.const 1))
      (then (i32.store16 (i32.const 2048) (i32.const -1))))
    (if (i32.eq (local.get $k) (i32.const 2))
      (then (i32.store (i32.const 2048) (i32.const -1))))
    (if (i32.eq (local.get $k) (i32.const 3))
      (then (i64.store (i32.const 2048) (i64.const -1))))
    (if (i32.eq (local.get $k) (i32.const 4))
      (then (f32.store (i32.const 2048) (f32.reinterpret_i32 (i32.const -1)))))
    (if (i32.eq (local.get $k) (i32.const 5))
      (then (f64.store (i32.const 2048) (f64.reinterpret_i64 (i64.const -1)))))
    (loop $count
      (if (i32.eq (i32.load8_u (i32.add (i32.const 2048) (local.get $i))) (i32.const 255))
        (then (local.set $n (i32.add (local.get $n) (i32.const 1)))))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $count (i32.lt_u (local.get $i) (i32.const 8))))
    (local.get $n))

  (func $main (export "_start") (local $k i32)
    (loop $types
      (call $put_str (i32.add (i32.const 1024) (i32.shl (local.get $k) (i32.const 4))))
      (call $put_str (i32.const 1120))
      (call $put_int (call $measure (local.get $k)))
      (call $put_str (i32.const 1136))
      (local.set $k (i32.add (local.get $k) (i32.const 1)))
      (br_if $types (i32.lt_u (local.get $k) (i32.const 6))))
    (call $flush))
)
