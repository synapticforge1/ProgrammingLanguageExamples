;; Rosetta Code: Associative array/Iteration - https://rosettacode.org/wiki/Associative_array/Iteration
;; Transliterated from main_py.py (Rosetta Code has no WebAssembly solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
;; WebAssembly text format using WASI for output. Run: wasmtime run main_wasm.wat  (or wat2wasm first)
;; WebAssembly has no associative array: the pairs sit in a table of (key offset, key length, value), in insertion order.
(module
  (import "wasi_snapshot_preview1" "fd_write"
    (func $fd_write (param i32 i32 i32 i32) (result i32)))

  (memory (export "memory") 1)
  ;; 0..7 iovec, 8..11 bytes written, 64.. pair table (3 entries x 12 bytes: key offset, key length, value),
  ;; 128.. strings, 4096.. output buffer
  (global $out (mut i32) (i32.const 4096))

  (data (i32.const 128) "hello")             ;; 128, 5
  (data (i32.const 133) "world")             ;; 133, 5
  (data (i32.const 138) "!")                 ;; 138, 1
  (data (i32.const 144) "key = ")            ;; 144, 6
  (data (i32.const 150) ", value = ")        ;; 150, 10
  (data (i32.const 160) "value = ")          ;; 160, 8
  (data (i32.const 64)
    "\80\00\00\00" "\05\00\00\00" "\0d\00\00\00"   ;; hello, 13
    "\85\00\00\00" "\05\00\00\00" "\1f\00\00\00"   ;; world, 31
    "\8a\00\00\00" "\01\00\00\00" "\47\00\00\00")  ;; !, 71

  (func $putc (param $c i32)
    (i32.store8 (global.get $out) (local.get $c))
    (global.set $out (i32.add (global.get $out) (i32.const 1))))

  (func $put_str (param $p i32) (param $n i32) (local $i i32)
    (block $done
      (loop $next
        (br_if $done (i32.ge_u (local.get $i) (local.get $n)))
        (call $putc (i32.load8_u (i32.add (local.get $p) (local.get $i))))
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br $next))))

  ;; print a non-negative integer in decimal
  (func $put_int (param $v i32)
    (if (i32.ge_u (local.get $v) (i32.const 10))
      (then (call $put_int (i32.div_u (local.get $v) (i32.const 10)))))
    (call $putc (i32.add (i32.const 48) (i32.rem_u (local.get $v) (i32.const 10)))))

  (func $flush
    (i32.store (i32.const 0) (i32.const 4096))
    (i32.store (i32.const 4) (i32.sub (global.get $out) (i32.const 4096)))
    (drop (call $fd_write (i32.const 1) (i32.const 0) (i32.const 1) (i32.const 8)))
    (global.set $out (i32.const 4096)))

  (func $entry (param $i i32) (result i32)
    (i32.add (i32.const 64) (i32.mul (local.get $i) (i32.const 12))))

  (func $put_key (param $i i32)
    (call $put_str
      (i32.load (call $entry (local.get $i)))
      (i32.load (i32.add (call $entry (local.get $i)) (i32.const 4)))))

  (func $put_value (param $i i32)
    (call $put_int (i32.load (i32.add (call $entry (local.get $i)) (i32.const 8)))))

  (func $newline (call $putc (i32.const 10)))

  (func $main (export "_start") (local $i i32) (local $pass i32)
    ;; iterating over key-value pairs:
    (local.set $i (i32.const 0))
    (loop $pairs
      (call $put_str (i32.const 144) (i32.const 6))
      (call $put_key (local.get $i))
      (call $put_str (i32.const 150) (i32.const 10))
      (call $put_value (local.get $i))
      (call $newline)
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $pairs (i32.lt_u (local.get $i) (i32.const 3))))

    ;; iterating over keys, twice (as the Python version does with keys()):
    (local.set $pass (i32.const 0))
    (loop $again
      (local.set $i (i32.const 0))
      (loop $keys
        (call $put_str (i32.const 144) (i32.const 6))
        (call $put_key (local.get $i))
        (call $newline)
        (local.set $i (i32.add (local.get $i) (i32.const 1)))
        (br_if $keys (i32.lt_u (local.get $i) (i32.const 3))))
      (local.set $pass (i32.add (local.get $pass) (i32.const 1)))
      (br_if $again (i32.lt_u (local.get $pass) (i32.const 2))))

    ;; iterating over values:
    (local.set $i (i32.const 0))
    (loop $values
      (call $put_str (i32.const 160) (i32.const 8))
      (call $put_value (local.get $i))
      (call $newline)
      (local.set $i (i32.add (local.get $i) (i32.const 1)))
      (br_if $values (i32.lt_u (local.get $i) (i32.const 3))))

    (call $flush))
)
