;; Rosetta Code: Search a list - https://rosettacode.org/wiki/Search_a_list
;; Transliterated from main_c.c (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI for output. Run: wasmtime run main_wasm.wat  (or wat2wasm first)
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; Memory layout:
  ;;   0..7     iovec for fd_write      8..11  bytes-written result
  ;;   16..63   scratch for int->text   1024.. fixed data
  ;;   4096..   output buffer (flushed once at the end)
  (global $out (mut i32) (i32.const 4096))
  ;; strings are stored in fixed 24-byte NUL-padded slots
  (data (i32.const 1024)
    ;; Zig
    "\5a\69\67\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00"
    ;; Zag
    "\5a\61\67\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00"
    ;; Wally
    "\57\61\6c\6c\79\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00"
    ;; Ronald
    "\52\6f\6e\61\6c\64\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00"
    ;; Bush
    "\42\75\73\68\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00"
    ;; Krusty
    "\4b\72\75\73\74\79\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00"
    ;; Charlie
    "\43\68\61\72\6c\69\65\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00"
    ;; Bush
    "\42\75\73\68\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00"
    ;; Bozo
    "\42\6f\7a\6f\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00")
  (data (i32.const 2048)
    ;; Washington
    "\57\61\73\68\69\6e\67\74\6f\6e\00\00\00\00\00\00\00\00\00\00\00\00\00\00"
    ;; Bush
    "\42\75\73\68\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00\00")

  ;; ---- output helpers ----
  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  (func $put_int (param $v i32) (local $p i32)
    (if (i32.lt_s (local.get $v) (i32.const 0))
      (then
        (call $putc (i32.const 45)) ;; '-'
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

  ;; print a NUL-terminated string
  (func $put_str (param $s i32)
    (block $done
      (loop $next
        (br_if $done (i32.eqz (i32.load8_u (local.get $s))))
        (call $putc (i32.load8_u (local.get $s)))
        (local.set $s (i32.add (local.get $s) (i32.const 1)))
        (br $next))))

  ;; 1 if the two NUL-terminated strings are equal
  (func $streq (param $a i32) (param $b i32) (result i32)
    (block $ne
      (loop $next
        (br_if $ne (i32.ne (i32.load8_u (local.get $a)) (i32.load8_u (local.get $b))))
        (if (i32.eqz (i32.load8_u (local.get $a))) (then (return (i32.const 1))))
        (local.set $a (i32.add (local.get $a) (i32.const 1)))
        (local.set $b (i32.add (local.get $b) (i32.const 1)))
        (br $next)))
    (i32.const 0))

  ;; print a non-negative f64 with up to 2 decimals, trailing zeros trimmed
  (func $put_f64 (param $v f64) (local $n i32)
    (local.set $n (i32.trunc_f64_s (f64.nearest (f64.mul (local.get $v) (f64.const 100)))))
    (call $put_int (i32.div_u (local.get $n) (i32.const 100)))
    (if (i32.rem_u (local.get $n) (i32.const 100))
      (then
        (call $putc (i32.const 46)) ;; '.'
        (call $putc (i32.add (i32.const 48) (i32.div_u (i32.rem_u (local.get $n) (i32.const 100)) (i32.const 10))))
        (if (i32.rem_u (local.get $n) (i32.const 10))
          (then (call $putc (i32.add (i32.const 48) (i32.rem_u (local.get $n) (i32.const 10)))))))))

  (func $flush
    (i32.store (i32.const 0) (i32.const 4096))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 4096)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 4096)))

  ;; index of needle in haystack, or -1
  (func $search (param $needle i32) (result i32) (local $i i32)
    (block $done
      (loop $next
        (br_if $done (i32.ge_s (local.get $i) (i32.const 9)))
        (if (call $streq (i32.add (i32.const 1024) (i32.mul (local.get $i) (i32.const 24))) (local.get $needle))
          (then (return (local.get $i))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next)))
    (i32.const -1))

  (func (export "_start") (local $k i32) (local $idx i32) (local $needle i32)
    (block $done
      (loop $next
        (br_if $done (i32.ge_s (local.get $k) (i32.const 2)))
        (local.set $needle (i32.add (i32.const 2048) (i32.mul (local.get $k) (i32.const 24))))
        (local.set $idx (call $search (local.get $needle)))
        (if (i32.lt_s (local.get $idx) (i32.const 0))
          (then
            (call $put_str (local.get $needle))
            (call $put_str (i32.const 3072))) ;; " is not in haystack"
          (else
            (call $put_int (local.get $idx))
            (call $putc (i32.const 32))
            (call $put_str (local.get $needle))))
        (call $putc (i32.const 10))
        (local.set $k (i32.add (local.get $k) (i32.const 1)))
        (br $next)))
    (call $flush))

  (data (i32.const 3072) " is not in haystack\00"))
