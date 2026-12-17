;; Rosetta Code: Variable size/Set - https://rosettacode.org/wiki/Variable_size/Set
;; Transliterated from main_go.go (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly has no variable sizes of its own: values are i32, i64, f32 or f64, and the size of a variable is the
;; width of the store instruction that writes it to memory. Each size below is measured: 16 zero bytes are written,
;; the value (all bits set) is stored with the instruction for that type, and the bytes changed are counted.
;; A complex number is two floats, stored one after the other. WebAssembly text format using WASI for output.
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout: 0..7 iovec, 8..11 bytes-written, 16..63 digit scratch, 2048..2063 measuring area,
  ;; 3000.. label text, 4096.. output buffer (flushed once at the end)
  (global $out (mut i32) (i32.const 4096))

  (data (i32.const 3000) "i: ")       ;; 3000, 3
  (data (i32.const 3010) "r: ")       ;; 3010, 3
  (data (i32.const 3020) "f: ")       ;; 3020, 3
  (data (i32.const 3030) "c: ")       ;; 3030, 3
  (data (i32.const 3040) "iMin: ")    ;; 3040, 6
  (data (i32.const 3050) "rMin: ")    ;; 3050, 6
  (data (i32.const 3060) "fMin: ")    ;; 3060, 6
  (data (i32.const 3070) "cMin: ")    ;; 3070, 6
  (data (i32.const 3080) " bytes\n")  ;; 3080, 7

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

  ;; zero the measuring area
  (func $clear
    (i64.store (i32.const 2048) (i64.const 0))
    (i64.store (i32.const 2056) (i64.const 0)))

  ;; number of bytes of the measuring area that are 0xFF
  (func $count (result i32) (local $i i32) (local $n i32)
    (loop $next
      (if (i32.eq (i32.load8_u (i32.add (i32.const 2048) (local.get $i))) (i32.const 255))
        (then (local.set $n (i32.add (local.get $n) (i32.const 1)))))
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $next (i32.lt_u (local.get $i) (i32.const 16))))
    (local.get $n))

  (func $report (param $label i32) (param $len i32) (param $size i32)
    (call $put_str (local.get $label) (local.get $len))
    (call $put_int (local.get $size))
    (call $put_str (i32.const 3080) (i32.const 7)))

  (func (export "_start")
    ;; i: an i32 variable
    (call $clear)
    (i32.store (i32.const 2048) (i32.const -1))
    (call $report (i32.const 3000) (i32.const 3) (call $count))
    ;; r: a character as an i32 code point
    (call $clear)
    (i32.store (i32.const 2048) (i32.const -1))
    (call $report (i32.const 3010) (i32.const 3) (call $count))
    ;; f: an f64 variable
    (call $clear)
    (f64.store (i32.const 2048) (f64.reinterpret_i64 (i64.const -1)))
    (call $report (i32.const 3020) (i32.const 3) (call $count))
    ;; c: two f64 values
    (call $clear)
    (f64.store (i32.const 2048) (f64.reinterpret_i64 (i64.const -1)))
    (f64.store (i32.const 2056) (f64.reinterpret_i64 (i64.const -1)))
    (call $report (i32.const 3030) (i32.const 3) (call $count))
    ;; iMin: an i32 narrowed to 8 bits by i32.store8
    (call $clear)
    (i32.store8 (i32.const 2048) (i32.const -1))
    (call $report (i32.const 3040) (i32.const 6) (call $count))
    ;; rMin: a byte
    (call $clear)
    (i32.store8 (i32.const 2048) (i32.const 255))
    (call $report (i32.const 3050) (i32.const 6) (call $count))
    ;; fMin: an f32 variable
    (call $clear)
    (f32.store (i32.const 2048) (f32.reinterpret_i32 (i32.const -1)))
    (call $report (i32.const 3060) (i32.const 6) (call $count))
    ;; cMin: two f32 values
    (call $clear)
    (f32.store (i32.const 2048) (f32.reinterpret_i32 (i32.const -1)))
    (f32.store (i32.const 2052) (f32.reinterpret_i32 (i32.const -1)))
    (call $report (i32.const 3070) (i32.const 6) (call $count))
    (call $flush)))
